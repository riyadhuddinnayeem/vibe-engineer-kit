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

    # Define installation candidates
    $Candidates = @(
        @{ Source = (Join-Path $KitRoot "AGENTS.md"); Rel = "AGENTS.md" },
        @{ Source = (Join-Path $KitRoot ".agents\skills\vps-quick-fix\SKILL.md"); Rel = ".agents\skills\vps-quick-fix\SKILL.md" },
        @{ Source = (Join-Path $KitRoot ".agents\skills\vps-full-stack-architect\SKILL.md"); Rel = ".agents\skills\vps-full-stack-architect\SKILL.md" },
        @{ Source = (Join-Path $KitRoot ".agents\skills\vps-security-hardening\SKILL.md"); Rel = ".agents\skills\vps-security-hardening\SKILL.md" },
        @{ Source = (Join-Path $KitRoot ".agents\skills\ui-craft-anti-slop\SKILL.md"); Rel = ".agents\skills\ui-craft-anti-slop\SKILL.md" },
        @{ Source = (Join-Path $KitRoot ".agents\skills\docs-latex-pdf-studio\SKILL.md"); Rel = ".agents\skills\docs-latex-pdf-studio\SKILL.md" }
    )

    if ($WithTemplates) {
        $Candidates += @{
            Source = (Join-Path $KitRoot "templates\CODEBASE_MAP.template.md")
            Rel = "CODEBASE_MAP.template.md"
        }
    }

    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host " Vibe Engineer Kit — Pre-Installation Conflict Manifest" -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host "Target Workspace: $TargetDir"
    if ($DryRun) {
        Write-Host "Execution Mode:   DRY-RUN (Simulated)" -ForegroundColor Yellow
    }
    else {
        Write-Host "Execution Mode:   LIVE INSTALL" -ForegroundColor Green
    }
    Write-Host "--------------------------------------------------"

    $ConflictCount = 0
    $NewCount = 0

    foreach ($item in $Candidates) {
        $destPath = Join-Path $TargetDir $item.Rel
        if (Test-Path $destPath) {
            $ConflictCount++
            Write-Host "  [CONFLICT] Existing item will be backed up: $($item.Rel)" -ForegroundColor Yellow
        }
        else {
            $NewCount++
            Write-Host "  [NEW]      Fresh file will be installed: $($item.Rel)" -ForegroundColor Green
        }
    }

    Write-Host "--------------------------------------------------"
    Write-Host "Manifest Summary: $ConflictCount conflict(s) to back up, $NewCount new file(s) to create."
    Write-Host "=================================================="
    Write-Host ""

    if ($DryRun) {
        Write-Host "[DRY-RUN MODE] Simulating Vibe Engineer Kit installation into: $TargetDir" -ForegroundColor Cyan
    }
    else {
        Write-Host "Installing Vibe Engineer Kit into: $TargetDir" -ForegroundColor Cyan
    }

    function Backup-IfExists {
        param([string]$SourcePath, [string]$RelativeName)
        $DestPath = Join-Path $BackupDir $RelativeName
        $ExistingTarget = Join-Path $TargetDir $RelativeName
        if (Test-Path $ExistingTarget) {
            if ($script:DryRun) {
                Write-Host "  [dry-run] Would back up existing '$RelativeName' to $DestPath" -ForegroundColor Yellow
            }
            else {
                $DestParent = Split-Path -Parent $DestPath
                if (-not (Test-Path $DestParent)) {
                    New-Item -ItemType Directory -Force -Path $DestParent | Out-Null
                }
                Move-Item -Path $ExistingTarget -Destination $DestPath -Force
                $script:BackedUp = $true
                Write-Host "  [backed up] Existing '$RelativeName' safely moved to $DestPath" -ForegroundColor Yellow
            }
        }
    }

    foreach ($item in $Candidates) {
        Backup-IfExists -SourcePath $item.Source -RelativeName $item.Rel
        
        $DestFile = Join-Path $TargetDir $item.Rel
        if ($DryRun) {
            Write-Host "  [dry-run] Would install '$($item.Rel)' from $($item.Source)" -ForegroundColor Cyan
        }
        else {
            $DestParent = Split-Path -Parent $DestFile
            if (-not (Test-Path $DestParent)) {
                New-Item -ItemType Directory -Force -Path $DestParent | Out-Null
            }
            Copy-Item -Path $item.Source -Destination $DestFile -Force
            Write-Host "  [installed] $($item.Rel)" -ForegroundColor Green
        }
    }

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    if ($DryRun) {
        Write-Host " DRY-RUN COMPLETED SUCCESSFULLY" -ForegroundColor Cyan
        Write-Host " No changes were made to $TargetDir." -ForegroundColor Cyan
        Write-Host " Run without -DryRun to perform live installation." -ForegroundColor Cyan
    }
    else {
        Write-Host " INSTALLATION COMPLETED SUCCESSFULLY" -ForegroundColor Green
        if ($BackedUp) {
            Write-Host " Existing files were safely backed up to:" -ForegroundColor Yellow
            Write-Host "   $BackupDir" -ForegroundColor Yellow
        }
        Write-Host " Antigravity IDE and AGENTS.md workspace are ready." -ForegroundColor Green
    }
    Write-Host "==================================================" -ForegroundColor Cyan
}
catch {
    Write-Error "Installation failed: $_"
    exit 1
}
