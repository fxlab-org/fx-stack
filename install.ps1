# Installs the FX Stack skills for Claude Code, Codex and OpenCode on Windows.
#
#   .\install.ps1                       copy every skill
#   .\install.ps1 fxreview fxtest       copy only these
#   .\install.ps1 -Link                 link instead of copy (symlink, or junction without that privilege)
#   .\install.ps1 -Force                also replace folders this script didn't install
#   .\install.ps1 -Uninstall            remove the skills this script installed
#
# Destinations: ~\.claude\skills (Claude Code), ~\.agents\skills (Codex and other
# agents) and ~\.config\opencode\skills (OpenCode).
param(
    [Parameter(ValueFromRemainingArguments = $true)] [string[]] $Names,
    [switch] $Link,
    [switch] $Force,
    [switch] $Uninstall
)
$ErrorActionPreference = "Stop"

$src = Join-Path $PSScriptRoot "skills"
$prefix = "fx" # in a fork, your own: with "ab", fxtest is installed as abtest
$marker = ".fx-stack"
$destinations = @(
    (Join-Path $env:USERPROFILE ".claude\skills"),
    (Join-Path $env:USERPROFILE ".agents\skills"),
    (Join-Path $env:USERPROFILE ".config\opencode\skills")
)

$all = Get-ChildItem -Directory $src | Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } | ForEach-Object { $_.Name }
if (-not $Names -or $Names.Count -eq 0) { $Names = $all }
foreach ($name in $Names) {
    if ($all -notcontains $name) { throw "Unknown skill: $name" }
}

if ($Link -and $prefix -ne "fx") { throw "-Link can't rename the skills: install a copy, or go back to the fx prefix" }

# With another prefix, renames every skill this repo has wherever a copied text mentions it.
function Rename-Mentions([string] $folder) {
    $suffixes = ($all | Where-Object { $_ -like "fx*" } | ForEach-Object { $_.Substring(2) }) -join "|"
    Get-ChildItem -Recurse -File -Filter "*.md" $folder | ForEach-Object {
        $text = [System.IO.File]::ReadAllText($_.FullName)
        $text = $text -creplace "(?<![\w-])fx(?=($suffixes)(?![\w-]))", $prefix
        [System.IO.File]::WriteAllText($_.FullName, $text)
    }
}

function Test-Ours([System.IO.FileSystemInfo] $item, [string] $name) {
    if ($item.LinkType) { return ([string]$item.Target -eq (Join-Path $src $name)) }
    return (Test-Path (Join-Path $item.FullName $marker))
}

function Remove-Target([System.IO.FileSystemInfo] $item) {
    if ($item.LinkType) {
        # Only the link: a recursive delete would empty the folder it points to.
        [System.IO.Directory]::Delete($item.FullName)
    }
    else {
        Remove-Item -Recurse -Force $item.FullName
    }
}

foreach ($dest in $destinations) {
    if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }

    foreach ($name in $Names) {
        $target = Join-Path $dest ($name -creplace "^fx", $prefix)
        $source = Join-Path $src $name
        $existing = Get-Item $target -Force -ErrorAction SilentlyContinue

        if ($Uninstall) {
            if ($existing) {
                if (Test-Ours $existing $name) { Remove-Target $existing; Write-Host "Removed $target" }
                else { Write-Host "Skipped ${target}: not installed by FX Stack" -ForegroundColor Yellow }
            }
            continue
        }

        if ($existing) {
            if ($existing.LinkType -or (Test-Ours $existing $name) -or $Force) { Remove-Target $existing }
            else {
                Write-Host "Skipped ${target}: a folder FX Stack didn't install (use -Force to replace it)" -ForegroundColor Yellow
                continue
            }
        }

        if ($Link) {
            try { New-Item -ItemType SymbolicLink -Path $target -Target $source | Out-Null }
            catch { New-Item -ItemType Junction -Path $target -Target $source | Out-Null }
            Write-Host "Linked $name -> $target" -ForegroundColor Green
        }
        else {
            Copy-Item -Recurse $source $target
            if ($prefix -ne "fx") { Rename-Mentions $target }
            Set-Content -Path (Join-Path $target $marker) -Value "fx-stack"
            Write-Host "Copied $name -> $target" -ForegroundColor Green
        }
    }
}

if ($Uninstall) { Write-Host "FX Stack skills removed" -ForegroundColor Green }
else { Write-Host "FX Stack skills installed ($($Names.Count))" -ForegroundColor Green }
