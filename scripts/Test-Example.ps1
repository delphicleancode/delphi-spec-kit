$ErrorActionPreference='Stop'
$Out=Join-Path ([IO.Path]::GetTempPath()) ('discount-'+[guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($Out)
Push-Location (Join-Path (Split-Path $PSScriptRoot) 'examples/discount')
try{
    $Started=[datetime]::UtcNow
    & dcc32 -B -DCI "-E$Out" "-N0$Out" DiscountTests.dpr
    $BuildCode=$LASTEXITCODE
    if($BuildCode){throw "Compilation failed with exit code $BuildCode"}
    $Report=Join-Path $Out 'DiscountTests.xml'
    & "$Out/DiscountTests.exe" "--xmlfile:$Report" --exitbehavior:Continue
    if($LASTEXITCODE){throw "Tests failed. Inspect $Report"}
    & "$PSScriptRoot/Test-Evidence.ps1" -Report $Report -Matrix ./cases.csv -RequiredId AC-01,AC-02,AC-03 -StartedUtc $Started -BuildExitCode $BuildCode
    Write-Output "Report $Report"
}finally{Pop-Location}
