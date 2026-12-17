<#
.SYNOPSIS
    Vibe Engineer Kit — Safe Windows PowerShell Installer for Antigravity IDE.
.EXAMPLE
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app"
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app" -WithTemplates
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app" -DryRun
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TargetDir = "",
    [switch]$WithTemplates,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
try {
    $KitRoot = Split-Path -Parent $PSScriptRoot

    if ([string]::IsNullOrWhiteSpace($TargetDir)) {
        $TargetDir = Read-Host "Enter your project/workspace folder path (or '.' for current dir)"
    }

    if ([string]::IsNullOrWhiteSpace($TargetDir)) {
        $TargetDir = "."
    }

    if (-not (Test-Path -Path $TargetDir -PathType Container)) {
        Write-Error "Target directory does not exist or is not a directory: $TargetDir"
        exit 1
    }

    $TargetDir = (Resolve-Path $TargetDir).Path

    # Pre-flight write permission validation across Windows/PowerShell
    $TestPermPath = Join-Path $TargetDir ".agents-test-write"
    try {
        if (-not (Test-Path $TestPermPath)) {
            New-Item -ItemType Directory -Force -Path $TestPermPath | Out-Null
            Remove-Item -Path $TestPermPath -Force -Recurse | Out-Null
        }
    }
    catch {
        Write-Error "Target directory is not writable (permission denied): $TargetDir. $_"
        exit 1
    }

    $Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $BackupDir = Join-Path $TargetDir ".agents\.backup-vibe-kit-$Timestamp"
    $BackedUp = $false

    function Backup-IfExists {
        param([string]$SourcePath, [string]$RelativeName)
        if (Test-Path $SourcePath) {
            $DestPath = Join-Path $BackupDir $RelativeName
            if ($script:DryRun) {
                Write-Host "  [dry-run] Would back up existing '$RelativeName' to $DestPath" -ForegroundColor Yellow
            }
            else {
                $DestParent = Split-Path -Parent $DestPath
                if (-not (Test-Path $DestParent)) {
                    New-Item -ItemType Directory -Force -Path $DestParent | Out-Null
                }
                Move-Item -Path $SourcePath -Destination $DestPath -Force
                $script:BackedUp = $true
                Write-Host "  [backed up] Existing '$RelativeName' safely moved to $DestPath" -ForegroundColor Yellow
            }
        }
    }

    if ($DryRun) {
        Write-Host "[DRY RUN MODE] Simulating Vibe Engineer Kit installation into: $TargetDir" -ForegroundColor Cyan
    }
    else {
        Write-Host "Installing Vibe Engineer Kit into: $TargetDir" -ForegroundColor Cyan
    }

    # 1. AGENTS.md
    Backup-IfExists -SourcePath (Join-Path $TargetDir "AGENTS.md") -RelativeName "AGENTS.md"
    if ($DryRun) {
        Write-Host "  [dry-run] Would copy AGENTS.md -> $(Join-Path $TargetDir 'AGENTS.md')" -ForegroundColor DarkCyan
    }
    else {
        Copy-Item -Path (Join-Path $KitRoot "AGENTS.md") -Destination (Join-Path $TargetDir "AGENTS.md") -Force
    }

    # 2. 5 Modular Skills
    $SkillsTarget = Join-Path $TargetDir ".agents\skills"
    if (-not $DryRun -and -not (Test-Path $SkillsTarget)) {
        New-Item -ItemType Directory -Force -Path $SkillsTarget | Out-Null
    }

    $Skills = @(
        "vps-quick-fix",
        "vps-full-stack-architect",
        "vps-security-hardening",
        "ui-craft-anti-slop",
        "docs-latex-pdf-studio"
    )

    foreach ($skill in $Skills) {
        $DestSkill = Join-Path $SkillsTarget $skill
        Backup-IfExists -SourcePath $DestSkill -RelativeName "skills\$skill"
        if ($DryRun) {
            Write-Host "  [dry-run] Would copy skill $skill -> $DestSkill" -ForegroundColor DarkCyan
        }
        else {
            Copy-Item -Path (Join-Path $KitRoot ".agents\skills\$skill") -Destination $DestSkill -Recurse -Force
        }
    }

    # 3. Optional cursor-rules/ synchronization
    $CursorRulesKit = Join-Path $KitRoot "cursor-rules"
    if (Test-Path $CursorRulesKit) {
        $CursorRulesTarget = Join-Path $TargetDir ".cursor\rules"
        if (-not $DryRun -and -not (Test-Path $CursorRulesTarget)) {
            New-Item -ItemType Directory -Force -Path $CursorRulesTarget | Out-Null
        }
        foreach ($ruleFile in Get-ChildItem -Path $CursorRulesKit -File) {
            $DestRule = Join-Path $CursorRulesTarget $ruleFile.Name
            Backup-IfExists -SourcePath $DestRule -RelativeName ".cursor\rules\$($ruleFile.Name)"
            if ($DryRun) {
                Write-Host "  [dry-run] Would copy rule $($ruleFile.Name) -> $DestRule" -ForegroundColor DarkCyan
            }
            else {
                Copy-Item -Path $ruleFile.FullName -Destination $DestRule -Force
            }
        }
    }

    # 4. Optional templates synchronization
    if ($WithTemplates) {
        $TemplatesKit = Join-Path $KitRoot "templates"
        if (Test-Path $TemplatesKit) {
            foreach ($tpl in Get-ChildItem -Path $TemplatesKit -File) {
                $TargetName = $tpl.Name -replace "\.template\.", "." -replace "\.template$", ""
                $TargetTplPath = Join-Path $TargetDir $TargetName
                if (-not (Test-Path $TargetTplPath)) {
                    if ($DryRun) {
                        Write-Host "  [dry-run] Would initialize template $($tpl.Name) -> $TargetTplPath" -ForegroundColor DarkCyan
                    }
                    else {
                        Copy-Item -Path $tpl.FullName -Destination $TargetTplPath -Force
                        Write-Host "  [initialized] Template created: $TargetName" -ForegroundColor Green
                    }
                }
                else {
                    if ($DryRun) {
                        Write-Host "  [dry-run] Would skip existing template target: $TargetName" -ForegroundColor DarkCyan
                    }
                    else {
                        Write-Host "  [skipped] $TargetName already exists; left untouched." -ForegroundColor DarkYellow
                    }
                }
            }
        }
    }

    if ($DryRun) {
        Write-Host "[DRY RUN COMPLETE] No changes were made to $TargetDir." -ForegroundColor Cyan
    }
    else {
        Write-Host "Vibe Engineer Kit installation successfully completed!" -ForegroundColor Green
        if ($BackedUp) {
            Write-Host "Previous workspace files were safely backed up to: $BackupDir" -ForegroundColor Yellow
        }
    }
}
catch {
    Write-Error "Installation failed: $_"
    exit 1
}
