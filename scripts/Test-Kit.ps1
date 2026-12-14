$ErrorActionPreference='Stop'
$Root=Split-Path $PSScriptRoot
$TempRoot=Join-Path ([IO.Path]::GetTempPath()) ('kit-'+[guid]::NewGuid().ToString('N'))
$SkillFiles=Get-ChildItem -LiteralPath (Join-Path $Root '.agents/skills') -File -Recurse -Filter SKILL.md
$Guide=[IO.File]::ReadAllText((Join-Path $Root 'docs/commands.md'))
foreach($SkillFile in $SkillFiles){
    $Name=$SkillFile.Directory.Name
    $SkillText=[IO.File]::ReadAllText($SkillFile.FullName)
    if($SkillText -notmatch "(?m)^name: $Name\r?$"){throw "Skill name mismatch in $Name"}
    if($SkillText -notmatch '\((/[a-z.:\-]+)\)' -or !$Guide.Contains($Matches[1])){throw "Missing command for $Name"}
    foreach($Agent in '.claude','.gemini'){
        $Mirror=Join-Path $Root "$Agent/skills/$Name/SKILL.md"
        if($SkillText -cne [IO.File]::ReadAllText($Mirror)){throw "Adapter drift for $Name"}
    }
}
$Installer=Join-Path $Root 'Install.ps1'
function Get-Manifest {
    (Get-ChildItem -LiteralPath $TempRoot -Recurse -Force -File | Sort-Object FullName |
        Get-FileHash | ForEach-Object {"$($_.Path) $($_.Hash)"}) -join '`n'
}
foreach($File in Get-ChildItem -Path $Root -Recurse -Force -Filter '*.md' -File){
    $Text=[IO.File]::ReadAllText($File.FullName)
    foreach($Match in [regex]::Matches($Text,'\]\(([^)#:\s]+)(?:#[^)]*)?\)')){
        $Link=Join-Path $File.DirectoryName $Match.Groups[1].Value
        if(!(Test-Path -LiteralPath $Link)){throw "Broken link $Link"}
    }
}
try {
    & $Installer -Target $TempRoot -WhatIf
    if(Test-Path -LiteralPath $TempRoot){throw 'Simulation wrote files'}
    [void][IO.Directory]::CreateDirectory($TempRoot)
    [IO.File]::WriteAllText("$TempRoot/AGENTS.md",'Original instructions')
    & $Installer -Target $TempRoot -Agent Codex
    if(Test-Path "$TempRoot/.claude"){throw 'Unexpected adapter'}
    & $Installer -Target $TempRoot
    foreach($Adapter in '.agents','.claude','.kiro','.cursor','.github','.gemini'){
        if(!(Test-Path "$TempRoot/$Adapter")){throw "Missing $Adapter"}
    }
    $Skill=Get-ChildItem "$TempRoot/.agents" -Filter SKILL.md -Recurse | Select-Object -First 1
    if(!$Skill){throw 'Missing Codex skills'}
    [IO.File]::AppendAllText($Skill.FullName,'Custom edit')
    $Before=Get-Manifest
    & $Installer -Target $TempRoot
    if($Before -cne (Get-Manifest)){throw 'Install changed customized files'}
    if(![IO.File]::ReadAllText("$TempRoot/AGENTS.md").StartsWith('Original instructions')){throw 'Lost user content'}
    Write-Output 'PASS links, simulation, adapter selection, customization and repeat installation'
}finally{
    if((Split-Path $TempRoot -Leaf) -match '^kit-[0-9a-f]{32}$' -and (Test-Path -LiteralPath $TempRoot)){
        Remove-Item -LiteralPath $TempRoot -Recurse -Force
    }
}
