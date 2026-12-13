/// <summary>
/// DUnitX unit tests for TFileCopierService.
/// Uses temporary directories created and destroyed in each test.
/// </summary>
unit FileCopy.Service.Copier.Tests;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  System.IOUtils,
  System.Types,
  DUnitX.TestFramework,
  FileCopy.Service.Copier;

type
  [TestFixture]
  TFileCopierServiceTest = class
  private
    FService: IFileCopierService;
    FTempDir: string;
    FSourceDir: string;
    FDestDir: string;
    procedure CreateTempFiles(ACount: Integer);
    procedure AssertCopiedFile(const AFileName: string);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure ListFiles_WithFiles_ReturnsAllSourceFiles;

    [Test]
    procedure ListFiles_EmptyDirectory_ReturnsEmptyArray;

    [Test]
    procedure ListFiles_NonExistentDirectory_RaisesException;

    [Test]
    procedure CopyFiles_WithFiles_CopiesAllFiles;

    [Test]
    procedure CopyFiles_NonExistentSource_RaisesException;

    [Test]
    procedure CopyFiles_NonExistentDest_CreatesDirectory;

    [Test]
    procedure CopyFiles_WithCallback_ReportsProgress;

    [Test]
    procedure CopyFiles_EmptySource_ReturnsZero;

    [Test]
    procedure CopyFiles_ExistingFile_OverwritesDestination;
  end;

implementation

{ TFileCopierServiceTest }

procedure TFileCopierServiceTest.Setup;
begin
  FService := TFileCopierService.Create;
  FTempDir := TPath.Combine(TPath.GetTempPath, 'FileCopyTest_' + TGUID.NewGuid.ToString);
  FSourceDir := TPath.Combine(FTempDir, 'source');
  FDestDir := TPath.Combine(FTempDir, 'dest');
  TDirectory.CreateDirectory(FSourceDir);
end;

procedure TFileCopierServiceTest.TearDown;
begin
  if TDirectory.Exists(FTempDir) then
    TDirectory.Delete(FTempDir, True);
end;

procedure TFileCopierServiceTest.CreateTempFiles(ACount: Integer);
var
  I: Integer;
  LFilePath: string;
begin
  for I := 1 to ACount do
  begin
    LFilePath := TPath.Combine(FSourceDir, Format('file_%d.txt', [I]));
    TFile.WriteAllText(LFilePath, Format('Contents of the %d file', [I]));
  end;
end;

procedure TFileCopierServiceTest.AssertCopiedFile(const AFileName: string);
var
  LSourceFile: string;
  LDestFile: string;
begin
  LSourceFile := TPath.Combine(FSourceDir, AFileName);
  LDestFile := TPath.Combine(FDestDir, AFileName);
  Assert.IsTrue(TFile.Exists(LDestFile), AFileName);
  Assert.AreEqual(TFile.ReadAllText(LSourceFile),
    TFile.ReadAllText(LDestFile), AFileName);
end;

procedure TFileCopierServiceTest.ListFiles_WithFiles_ReturnsAllSourceFiles;
var
  LFiles: TStringDynArray;
begin
  CreateTempFiles(3);

  LFiles := FService.ListFiles(FSourceDir);

  Assert.AreEqual(3, Length(LFiles));
  Assert.IsTrue(TArray.Contains<string>(LFiles, TPath.Combine(FSourceDir, 'file_1.txt')));
  Assert.IsTrue(TArray.Contains<string>(LFiles, TPath.Combine(FSourceDir, 'file_2.txt')));
  Assert.IsTrue(TArray.Contains<string>(LFiles, TPath.Combine(FSourceDir, 'file_3.txt')));
end;

procedure TFileCopierServiceTest.ListFiles_EmptyDirectory_ReturnsEmptyArray;
var
  LFiles: TStringDynArray;
begin
  LFiles := FService.ListFiles(FSourceDir);

  Assert.AreEqual(0, Length(LFiles));
end;

procedure TFileCopierServiceTest.ListFiles_NonExistentDirectory_RaisesException;
begin
  Assert.WillRaise(
    procedure
    begin
      FService.ListFiles(TPath.Combine(FTempDir, 'missing'));
    end,
    EDirectoryNotFoundException);
end;

procedure TFileCopierServiceTest.CopyFiles_WithFiles_CopiesAllFiles;
var
  LCopied: Integer;
  LDestFiles: TStringDynArray;
begin
  CreateTempFiles(3);

  LCopied := FService.CopyFiles(FSourceDir, FDestDir);

  Assert.AreEqual(3, LCopied);
  LDestFiles := TDirectory.GetFiles(FDestDir);
  Assert.AreEqual(3, Length(LDestFiles));
  AssertCopiedFile('file_1.txt');
  AssertCopiedFile('file_2.txt');
  AssertCopiedFile('file_3.txt');
end;

procedure TFileCopierServiceTest.CopyFiles_NonExistentSource_RaisesException;
begin
  Assert.WillRaise(
    procedure
    begin
      FService.CopyFiles(TPath.Combine(FTempDir, 'missing'), FDestDir);
    end,
    EDirectoryNotFoundException);
end;

procedure TFileCopierServiceTest.CopyFiles_NonExistentDest_CreatesDirectory;
var
  LCopied: Integer;
begin
  CreateTempFiles(1);

  LCopied := FService.CopyFiles(FSourceDir, FDestDir);

  Assert.AreEqual(1, LCopied);
  Assert.IsTrue(TDirectory.Exists(FDestDir));
end;

procedure TFileCopierServiceTest.CopyFiles_WithCallback_ReportsProgress;
const
  FILE_COUNT = 3;
var
  LCallbackCount: Integer;
  LReportedNames: TArray<string>;
begin
  CreateTempFiles(FILE_COUNT);
  SetLength(LReportedNames, FILE_COUNT);
  LCallbackCount := 0;

  FService.CopyFiles(FSourceDir, FDestDir,
    procedure(const AFileName: string; ACurrent, ATotal: Integer)
    begin
      Assert.IsTrue(LCallbackCount < FILE_COUNT);
      Assert.AreEqual(LCallbackCount + 1, ACurrent);
      Assert.AreEqual(FILE_COUNT, ATotal);
      Assert.IsFalse(TArray.Contains<string>(LReportedNames, AFileName));
      AssertCopiedFile(AFileName);
      LReportedNames[LCallbackCount] := AFileName;
      Inc(LCallbackCount);
    end);

  Assert.AreEqual(FILE_COUNT, LCallbackCount);
end;

procedure TFileCopierServiceTest.CopyFiles_EmptySource_ReturnsZero;
var
  LCopied: Integer;
begin
  LCopied := FService.CopyFiles(FSourceDir, FDestDir);

  Assert.AreEqual(0, LCopied);
end;

procedure TFileCopierServiceTest.CopyFiles_ExistingFile_OverwritesDestination;
var
  LDestFile: string;
begin
  CreateTempFiles(1);
  TDirectory.CreateDirectory(FDestDir);
  LDestFile := TPath.Combine(FDestDir, 'file_1.txt');
  TFile.WriteAllText(LDestFile, 'old content');

  FService.CopyFiles(FSourceDir, FDestDir);

  AssertCopiedFile('file_1.txt');
end;

initialization
  TDUnitX.RegisterTestFixture(TFileCopierServiceTest);

end.

