#Requires -Version 5.1
<#
.SYNOPSIS
  Installs design skills for Cursor (project + global).

.DESCRIPTION
  Syncs skills from skills/ and ui-ux-pro-max-skills/.claude/skills/
  into .cursor/skills/ (project) and %USERPROFILE%\.cursor\skills\ (global).
#>
param(
    [switch]$ProjectOnly,
    [switch]$GlobalOnly,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ProjectSkillsDir = Join-Path $Root ".cursor\skills"
$GlobalSkillsDir = Join-Path $env:USERPROFILE ".cursor\skills"
$UupmSource = Join-Path $Root "skills\ui-ux-pro-max-skills\.claude\skills"

$SimpleSkills = @(
    "frontend-design",
    "design-taste-frontend",
    "shadcn-ui",
    "web-design-guidelines"
)

$UupmSkills = @(
    @{ SourceFolder = "design";        TargetName = "design" }
    @{ SourceFolder = "brand";         TargetName = "brand" }
    @{ SourceFolder = "design-system"; TargetName = "design-system" }
    @{ SourceFolder = "slides";        TargetName = "slides" }
    @{ SourceFolder = "ui-styling";    TargetName = "ui-styling" }
    @{ SourceFolder = "banner-design"; TargetName = "banner-design" }
)

$CkmNameMap = @{
    "ckm:design"        = "design"
    "ckm:brand"         = "brand"
    "ckm:design-system" = "design-system"
    "ckm:slides"        = "slides"
    "ckm:ui-styling"    = "ui-styling"
    "ckm:banner-design" = "banner-design"
}

function Write-Step([string]$Message) {
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Ensure-Dir([string]$Path) {
    if (-not (Test-Path $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
    }
}

function Test-SkillInstalled([string]$TargetDir, [string]$SkillName) {
    return Test-Path (Join-Path (Join-Path $TargetDir $SkillName) "SKILL.md")
}

function Copy-SkillTree([string]$Source, [string]$Destination, [switch]$Overwrite) {
    if (-not (Test-Path $Source)) {
        throw "Source not found: $Source"
    }
    if ((Test-Path $Destination) -and -not $Overwrite) {
        Write-Host "  skip (exists): $Destination" -ForegroundColor Yellow
        return $false
    }
    if (Test-Path $Destination) {
        Remove-Item -Recurse -Force $Destination
    }
    Copy-Item -Recurse -Force $Source $Destination
    return $true
}

function Fix-CkmFrontmatter([string]$SkillDir, [string]$TargetName) {
    $skillMd = Join-Path $SkillDir "SKILL.md"
    if (-not (Test-Path $skillMd)) { return }
    $content = Get-Content $skillMd -Raw -Encoding UTF8
    foreach ($entry in $CkmNameMap.GetEnumerator()) {
        $content = $content -replace "name:\s*$([regex]::Escape($entry.Key))", "name: $($entry.Value)"
    }
    if ($content -notmatch "name:\s*$TargetName") {
        $content = $content -replace "name:\s*[^\r\n]+", "name: $TargetName"
    }
    Set-Content -Path $skillMd -Value $content -Encoding UTF8 -NoNewline
}

function Fix-UupmFrontmatter([string]$SkillMdPath) {
    if (-not (Test-Path $SkillMdPath)) { return }
    $content = Get-Content $SkillMdPath -Raw -Encoding UTF8
    if ($content -match '(?s)^---\s*\r?\nname:\s*ui-ux-pro-max') { return }
    $frontmatter = @"
---
name: ui-ux-pro-max
description: >-
  UI/UX design intelligence for web and mobile. Includes styles, color palettes,
  font pairings, UX guidelines, and chart types across multiple stacks. Use when
  planning, building, reviewing, or improving UI structure, visual design,
  interaction patterns, landing pages, dashboards, or accessibility.
---

"@
    if ($content -match '^#\s*ui-ux-pro-max') {
        $content = $content -replace '^#\s*ui-ux-pro-max\s*\r?\n', ''
    }
    Set-Content -Path $SkillMdPath -Value ($frontmatter + "`n" + $content.TrimStart()) -Encoding UTF8 -NoNewline
}

function Fix-PythonPaths([string]$SkillMdPath, [string]$ScriptPrefix) {
    if (-not (Test-Path $SkillMdPath)) { return }
    $content = Get-Content $SkillMdPath -Raw -Encoding UTF8
    $content = $content -replace "python3 skills/ui-ux-pro-max/", "py $ScriptPrefix"
    $content = $content -replace "python3 --version \|\| python --version", "py --version"
    Set-Content -Path $SkillMdPath -Value $content -Encoding UTF8 -NoNewline
}

function Install-ToTarget([string]$TargetRoot, [string]$Label) {
    Write-Step "Installing to $Label ($TargetRoot)"
    Ensure-Dir $TargetRoot

    foreach ($skill in $SimpleSkills) {
        $source = Join-Path $Root "skills\$skill"
        $dest = Join-Path $TargetRoot $skill
        if (Copy-SkillTree $source $dest -Overwrite:$Force) {
            Write-Host "  + $skill" -ForegroundColor Green
        }
    }

    foreach ($entry in $UupmSkills) {
        $source = Join-Path $UupmSource $entry.SourceFolder
        $dest = Join-Path $TargetRoot $entry.TargetName
        if (Copy-SkillTree $source $dest -Overwrite:$Force) {
            Fix-CkmFrontmatter $dest $entry.TargetName
            Write-Host "  + $($entry.TargetName) (ui-ux-pro-max bundle)" -ForegroundColor Green
        }
    }

    $uupmProject = Join-Path $Root ".cursor\skills\ui-ux-pro-max"
    $uupmDest = Join-Path $TargetRoot "ui-ux-pro-max"
    if ($Label -eq "project") {
        if (-not (Test-Path $uupmProject)) {
            Write-Host "  ! ui-ux-pro-max missing. Run: uipro init --ai cursor --force" -ForegroundColor Red
        } else {
            $skillMd = Join-Path $uupmProject "SKILL.md"
            Fix-UupmFrontmatter $skillMd
            Fix-PythonPaths $skillMd ".cursor/skills/ui-ux-pro-max/"
            Write-Host "  + ui-ux-pro-max (paths fixed)" -ForegroundColor Green
        }
    } else {
        if (-not (Test-Path $uupmProject)) {
            Write-Host "  ! ui-ux-pro-max missing in project. Run: uipro init --ai cursor --force" -ForegroundColor Red
        } elseif (Copy-SkillTree $uupmProject $uupmDest -Overwrite:$Force) {
            $globalPrefix = "$($env:USERPROFILE -replace '\\','/')/.cursor/skills/ui-ux-pro-max/"
            $skillMd = Join-Path $uupmDest "SKILL.md"
            Fix-UupmFrontmatter $skillMd
            Fix-PythonPaths $skillMd $globalPrefix
            Write-Host "  + ui-ux-pro-max (global copy)" -ForegroundColor Green
        }
    }
}

function New-UupmJunction {
    $link = Join-Path $Root "skills\ui-ux-pro-max"
    $target = Join-Path $Root ".cursor\skills\ui-ux-pro-max"
    if (-not (Test-Path $target)) { return }
    if (Test-Path $link) {
        $item = Get-Item $link -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { return }
        Remove-Item -Recurse -Force $link
    }
    cmd /c mklink /J "$link" "$target" | Out-Null
    Write-Host "  junction: skills/ui-ux-pro-max -> .cursor/skills/ui-ux-pro-max" -ForegroundColor Green
}

function Validate-Skills([string]$TargetRoot) {
    Write-Step "Validating $TargetRoot"
    $allSkills = $SimpleSkills + @("ui-ux-pro-max") + ($UupmSkills | ForEach-Object { $_.TargetName })
    $ok = 0
    $fail = 0
    foreach ($name in $allSkills) {
        $skillMd = Join-Path (Join-Path $TargetRoot $name) "SKILL.md"
        if (-not (Test-Path $skillMd)) {
            Write-Host "  x missing: $name" -ForegroundColor Red
            $fail++
            continue
        }
        $raw = Get-Content $skillMd -Raw -Encoding UTF8
        $name = $null
        if ($raw -match '(?s)^---\s*\r?\n(.*?)\r?\n---') {
            $fm = $Matches[1]
            if ($fm -match '(?m)^name:\s*([a-z0-9-]+)\s*$') {
                $name = $Matches[1]
            }
        }
        if (-not $name) {
            Write-Host "  x invalid name: $name" -ForegroundColor Red
            $fail++
            continue
        }
        if ($raw -notmatch '(?m)^description:') {
            Write-Host "  x missing description: $name" -ForegroundColor Red
            $fail++
            continue
        }
        Write-Host "  ok $name" -ForegroundColor Green
        $ok++
    }
    Write-Host "  $ok valid, $fail issues" -ForegroundColor $(if ($fail -eq 0) { "Green" } else { "Yellow" })
}

Write-Host "Design Skills Installer" -ForegroundColor White
Write-Host "Root: $Root"

if (-not $GlobalOnly) {
    Install-ToTarget $ProjectSkillsDir "project"
    New-UupmJunction
    Validate-Skills $ProjectSkillsDir
}

if (-not $ProjectOnly) {
    $protected = @("design-system", "nova-pagina")
    foreach ($name in $protected) {
        $path = Join-Path $GlobalSkillsDir $name
        if ((Test-Path $path) -and -not $Force) {
            Write-Host "  preserving existing global skill: $name" -ForegroundColor Yellow
        }
    }
    Install-ToTarget $GlobalSkillsDir "global"
    Validate-Skills $GlobalSkillsDir
}

Write-Step "Done"
Write-Host "Restart Cursor, then invoke skills with @skill-name (e.g. @ui-ux-pro-max)." -ForegroundColor White
