# Agent Spears & Agent Woods Installer (Windows)
$ErrorActionPreference = "Stop"

$SkillsDir = "$env:USERPROFILE\.claude\skills"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceDir = Join-Path $ScriptDir "skills"

Write-Host ""
Write-Host "=== Agent Spears & Agent Woods Installer ===" -ForegroundColor Cyan
Write-Host ""

# Check source exists
if (-not (Test-Path $SourceDir)) {
    Write-Host "ERROR: skills\ directory not found. Run this script from the repo root." -ForegroundColor Red
    exit 1
}

# Create skills directory if needed
if (-not (Test-Path $SkillsDir)) {
    New-Item -ItemType Directory -Path $SkillsDir -Force | Out-Null
}

# Count and install skills
$SkillFolders = Get-ChildItem -Path $SourceDir -Directory
$Installed = 0

Write-Host "Installing $($SkillFolders.Count) skills to $SkillsDir ..."
Write-Host ""

foreach ($folder in $SkillFolders) {
    $skillMd = Join-Path $folder.FullName "SKILL.md"
    if (Test-Path $skillMd) {
        $dest = Join-Path $SkillsDir $folder.Name
        Copy-Item -Path $folder.FullName -Destination $dest -Recurse -Force
        Write-Host "  + $($folder.Name)" -ForegroundColor Green
        $Installed++
    }
}

Write-Host ""
Write-Host "Done! $Installed skills installed to $SkillsDir" -ForegroundColor Cyan
Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Copy CLAUDE-TEMPLATE.md to ~\.claude\CLAUDE.md and customize it:"
Write-Host "   Copy-Item `"$ScriptDir\CLAUDE-TEMPLATE.md`" `"$env:USERPROFILE\.claude\CLAUDE.md`""
Write-Host ""
Write-Host "2. Open Claude Code and try:"
Write-Host '   "Elle, size the US residential solar market"'
Write-Host '   "Brit, build me a simple REST API"'
Write-Host ""
