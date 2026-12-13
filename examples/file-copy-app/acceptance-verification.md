# File copy service acceptance verification

The service criteria below make the behaviors in the [example plan](implementation_plan.md), [walkthrough](walkthrough_file-copy-app.md), and [service contract](FileCopy.Service.Copier.pas) explicit using the [kit's specification template](../../.specify/spec-template.md). They cover `ListFiles` and `CopyFiles`.

## Run and evidence

The December 13, 2026 run used Delphi 37.0 for Win32 and its bundled DUnitX. The clean build and console runner both exited with code 0. DUnitX reported 9 passed, 0 failed, and 0 ignored. The table was filled by checking each named case under `TFileCopierServiceTest` in the [NUnit XML report](FileCopyTests.results.xml). The saved XML uses the executable's basename in place of its local absolute path.

| ID | Acceptance criterion | DUnitX test case | XML result |
| --- | --- | --- | --- |
| AC-01 | When the source directory contains files, the service shall return the paths of those files. | `ListFiles_WithFiles_ReturnsAllSourceFiles` | Success |
| AC-02 | When the source directory is empty, the service shall return an empty list. | `ListFiles_EmptyDirectory_ReturnsEmptyArray` | Success |
| AC-03 | When asked to list a missing source directory, the service shall raise `EDirectoryNotFoundException`. | `ListFiles_NonExistentDirectory_RaisesException` | Success |
| AC-04 | When the source contains files, the service shall copy them under their original names, preserve their contents, and return the number copied. | `CopyFiles_WithFiles_CopiesAllFiles` | Success |
| AC-05 | When asked to copy from a missing source directory, the service shall raise `EDirectoryNotFoundException`. | `CopyFiles_NonExistentSource_RaisesException` | Success |
| AC-06 | When the destination directory is missing, the service shall create it. | `CopyFiles_NonExistentDest_CreatesDirectory` | Success |
| AC-07 | When a progress callback is provided, the service shall call it once after each copy with the copied file's name, its one-based position, and the total. | `CopyFiles_WithCallback_ReportsProgress` | Success |
| AC-08 | When the source is empty, the service shall return zero files copied. | `CopyFiles_EmptySource_ReturnsZero` | Success |
| AC-09 | When the destination already contains a file with the same name, the service shall replace its contents with the source file's contents. | `CopyFiles_ExistingFile_OverwritesDestination` | Success |

A case that ran and failed is recorded as failed. A criterion with no corresponding executed case stays pending.

The run used this patch on base revision `9f7fc31d78a7ce0ef567a3a6db7ea653db2d46a6`. These Git blob IDs, obtained with `git hash-object`, identify the sources used for this report.

```text
5ad466dbcaeb20ba7b1a1df3b4431c564a001b47  FileCopyTests.dpr
cd2845f871c781e595601d182cea00dc7546e23b  FileCopy.Service.Copier.Tests.pas
506b827321ca2f0e774db81c6e439439fba36ac8  FileCopy.Service.Copier.pas
```

## Reproduce

From this example directory, run PowerShell with `dcc32` and the bundled DUnitX available.

```powershell
$OutputDir = Join-Path $env:TEMP ('FileCopyTests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $OutputDir | Out-Null
& dcc32 -B -DCI "-E$OutputDir" "-N0$OutputDir" FileCopyTests.dpr
if ($LASTEXITCODE -ne 0) { throw "Build failed with exit code $LASTEXITCODE" }
$Report = Join-Path $OutputDir 'FileCopyTests.results.xml'
& (Join-Path $OutputDir 'FileCopyTests.exe') "--xmlfile:$Report" --exitbehavior:Continue
Write-Output "Runner exit code $LASTEXITCODE. Report path $Report"
```
