program DiscountTests;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

uses
  DUnitX.TestFramework, DUnitX.Loggers.Xml.NUnit,
  Discount.Tests.Orders.Service;

procedure RunTests;
var
  LRunner: ITestRunner;
  LResults: IRunResults;
begin
  TDUnitX.CheckCommandLine;
  LRunner := TDUnitX.CreateRunner;
  LRunner.UseRTTI := True;
  LRunner.FailsOnNoAsserts := True;
  LRunner.AddLogger(TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile));
  LResults := LRunner.Execute;
  if not LResults.AllPassed then ExitCode := 1;
end;

begin
  RunTests;
end.
