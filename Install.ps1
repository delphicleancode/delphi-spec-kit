[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Target,
    [ValidateSet('All','Codex','Claude','Copilot','Cursor','Gemini','Antigravity','Kiro')]
    [string]$Agent='All'
)
$ErrorActionPreference='Stop'
$Kit='delphi-spec-kit'
$Destination=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Target)
$Utf8=[Text.UTF8Encoding]::new($false,$true)
$Selection=@('AGENTS.md','.specify')
$Adapters=@{
    Codex='.agents/skills'
    Claude='.claude'
    Copilot='.github/copilot-instructions.md'
    Cursor='.cursor/rules'
    Gemini='.gemini/skills'
    Antigravity='.gemini/skills'
    Kiro='.kiro/steering'
}
$Entries=@('AGENTS.md','.claude/CLAUDE.md','.github/copilot-instructions.md')
$Selection+=if($Agent -eq 'All'){$Adapters.Values}else{$Adapters[$Agent]}
$Checked=@{}
$Files=foreach($Path in ($Selection | Sort-Object -Unique)){
    Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot $Path) -Recurse -File -Force |
        Where-Object Extension -in '.md','.mdc'
}
foreach($File in $Files){
    $Relative=$File.FullName.Substring($PSScriptRoot.Length+1).Replace('\','/')
    $Out=Join-Path $Destination $Relative
    $Parent=Split-Path $Out
    for($Node=$Out; $Node -and !$Checked.ContainsKey($Node); $Node=Split-Path $Node){
        $Checked[$Node]=$true
        if((Test-Path -LiteralPath $Node) -and ((Get-Item -Force -LiteralPath $Node).Attributes -band [IO.FileAttributes]::ReparsePoint)){
            throw "Refusing to follow a link at $Node"
        }
    }
    $Body=[IO.File]::ReadAllText($File.FullName,$Utf8)
    $Start="<!-- $Kit begin -->"
    $End="<!-- $Kit end -->"
    $Marked="$Start`r`n$Body`r`n$End`r`n"
    $Workflow=$Body.IndexOf('## Optional Delphi workflow')
    if($Relative -in $Entries -and $Workflow -gt 0){
        $Addition="$Start`r`n"+$Body.Substring($Workflow)+"`r`n$End`r`n"
    }else{$Addition=$Marked}
    if(Test-Path -LiteralPath $Out){
        try {$Existing=$Utf8.GetString([IO.File]::ReadAllBytes($Out))}
        catch {Write-Warning "Cannot merge $Out as UTF-8. Preserved.";continue}
        if($Existing.TrimStart([char]0xFEFF) -ceq $Body){continue}
        if($Existing.Contains($Marked) -or $Existing.Contains($Addition)){continue}
        if($Existing -match '<!-- delphi-(spec-kit|superpowers|openspec|spec-driven) begin -->'){
            $Marked=$Addition
        }
        if($Relative -notin $Entries -or $Existing.Contains($Start) -or $Existing.Contains($End) -or $Existing.Contains([char]0)){
            Write-Warning "Conflict at $Out. Preserved. Review the source before merging."
            continue
        }
        Write-Warning "Keeping existing instructions and appending $Kit to $Out"
        if($PSCmdlet.ShouldProcess($Out,"Append marked $Kit instructions")){
            [IO.File]::AppendAllText($Out,"`r`n`r`n$Marked",$Utf8)
        }
    }elseif($PSCmdlet.ShouldProcess($Out,'Install')){
        [void][IO.Directory]::CreateDirectory($Parent)
        $Stream=[IO.File]::Open($Out,'CreateNew','Write','None')
        try {
            $Content=if($Relative -in $Entries){$Marked}else{$Body}
            $Bytes=$Utf8.GetBytes($Content)
            $Stream.Write($Bytes,0,$Bytes.Length)
        }finally{$Stream.Dispose()}
    }
}
