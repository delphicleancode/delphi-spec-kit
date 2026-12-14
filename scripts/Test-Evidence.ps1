# Evaluate only automated criteria. Review manual checks separately.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Report,
    [Parameter(Mandatory)][string]$Matrix,
    [Parameter(Mandatory)][string[]]$RequiredId,
    [Parameter(Mandatory)][datetime]$StartedUtc,
    [Parameter(Mandatory)][int]$BuildExitCode
)
$ErrorActionPreference='Stop'
if($BuildExitCode -ne 0){throw 'Build failed'}
$File=Get-Item -LiteralPath $Report
if($File.LastWriteTimeUtc -lt $StartedUtc.ToUniversalTime()){throw 'Report predates the build'}
$Xml=[xml]::new()
$Xml.XmlResolver=$null
$Xml.Load($File.FullName)
$Cases=$Xml.SelectNodes('//test-case')
$Rows=Import-Csv -LiteralPath $Matrix
$Incomplete=$false
foreach($Id in $RequiredId){
    $MatchesForId=@($Rows | Where-Object Id -CEQ $Id)
    if(!$MatchesForId.Count){
        $Incomplete=$true
        [pscustomobject]@{Id=$Id;Test='';Status='Pending'}
    }
    foreach($Row in $MatchesForId){
        $Found=@($Cases | Where-Object name -CEQ $Row.Test)
        $State='Pending'
        if($Found.Count -eq 1 -and $Found[0].executed -eq 'True'){
            $State=if($Found[0].result -eq 'Success'){'Passed'}else{'Failed'}
        }
        if($State -ne 'Passed'){$Incomplete=$true}
        [pscustomobject]@{Id=$Id;Test=$Row.Test;Status=$State}
    }
}
if($Incomplete -or !$Cases.Count -or @($Cases | Where-Object result -ne 'Success').Count){
    throw 'Evidence incomplete or unsuccessful'
}
