# Installation

Download or clone delphi-spec-kit. Copy `AGENTS.md`, `.specify/` and the relevant directories from [supported tools](supported-ai-tools.md) to the project root. Merge existing instructions manually. Keep the source checkout available for examples. No package manager or sibling checkout is required.

Alternatively run from the extracted kit in PowerShell.

```powershell
.\Install.ps1 -Target "C:\Projects\MyERP" -Agent All -WhatIf
.\Install.ps1 -Target "C:\Projects\MyERP" -Agent Codex
```

Choose Codex, Claude, Copilot, Cursor, Gemini, Antigravity, Kiro or All. The installer adds a marked instruction block to existing UTF-8 instruction files and preserves conflicting files. Review warnings and merge custom changes by hand. Reinstalling leaves existing blocks intact. For upgrades, compare the installed block with the current source before replacing it manually. Keep feature work separate from templates.
