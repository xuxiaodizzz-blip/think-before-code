<#
.SYNOPSIS
    Deploy Project Bootstrap skill to a project.

.DESCRIPTION
    Copies the project-bootstrap skill into the target project's .github/skills/ directory.
    This skill guides AI agents through the process of starting a new project from zero.

.PARAMETER Project
    Project root path (required).

.PARAMETER Lang
    Language: cn (Chinese, default) or en (English).

.EXAMPLE
    .\deploy.ps1 -Project D:\my-new-project
    .\deploy.ps1 -Project D:\my-new-project -Lang en
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Project,

    [ValidateSet("cn", "en")]
    [string]$Lang = "cn"
)

$ErrorActionPreference = "Stop"
$SkillDir = if ($Lang -eq "en") { Join-Path $PSScriptRoot "skill-en" } else { Join-Path $PSScriptRoot "skill" }

# ── Execute ──────────────────────────────────────────────────────

Write-Host ""
Write-Host "===  Project Bootstrap — Skill Deploy ($Lang)  ===" -ForegroundColor Magenta
Write-Host "Source: $SkillDir"
Write-Host "Target: $Project"

if (-not (Test-Path $SkillDir)) {
    Write-Error "Skill directory not found: $SkillDir"
    exit 1
}

if (-not (Test-Path $Project)) {
    Write-Error "Project path not found: $Project"
    exit 1
}

$targetDir = Join-Path $Project ".github\skills\project-bootstrap"

# Clean existing and copy fresh
if (Test-Path $targetDir) {
    Remove-Item $targetDir -Recurse -Force
    Write-Host "  Removed existing skill" -ForegroundColor DarkGray
}

Copy-Item $SkillDir $targetDir -Recurse -Force
Write-Host "  OK .github/skills/project-bootstrap/" -ForegroundColor Green

# Count files deployed
$fileCount = (Get-ChildItem $targetDir -Recurse -File).Count
Write-Host "  $fileCount files deployed" -ForegroundColor Cyan

Write-Host "`nDone. Use '#project-bootstrap' in Copilot Chat to invoke this skill." -ForegroundColor Green
