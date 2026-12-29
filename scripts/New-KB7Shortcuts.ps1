# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [string]$IconDirectory = (Join-Path $PSScriptRoot '..\icons'),
    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'TurtleBeach\Shortcuts'),
    [switch]$Overwrite
)
$ErrorActionPreference = 'Stop'
$iconDir = (Resolve-Path -LiteralPath $IconDirectory).ProviderPath
$outputDir = (New-Item -ItemType Directory -Path $OutputDirectory -Force).FullName
$apps = [ordered]@{
    'Battle.net' = @('Battle.net', 'Battle')
    'Discord'    = @('Discord')
    'Roblox'     = @('Roblox Player', 'Roblox')
    'Minecraft'  = @('Minecraft Launcher', 'Minecraft')
    'Chrome'     = @('Google Chrome', 'Chrome')
    'Steam'      = @('Steam')
}
$locations = @(
    [Environment]::GetFolderPath('DesktopDirectory')
    [Environment]::GetFolderPath('CommonDesktopDirectory')
    [Environment]::GetFolderPath('Programs')
    [Environment]::GetFolderPath('CommonPrograms')
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
$shortcuts = @(Get-ChildItem -LiteralPath $locations -Filter '*.lnk' -Recurse -File -ErrorAction SilentlyContinue)
$shell = New-Object -ComObject WScript.Shell
foreach ($app in $apps.Keys) {
    $icon = Join-Path $iconDir "$app-Dark.ico"
    if (-not (Test-Path -LiteralPath $icon -PathType Leaf)) {
        Write-Warning "Icon missing: $app"
        continue
    }
    $source = $null
    foreach ($name in $apps[$app]) {
        $source = $shortcuts | Where-Object { $_.BaseName -eq $name } | Select-Object -First 1
        if ($source) { break }
    }
    if (-not $source) {
        Write-Warning "No matching Windows shortcut for $app. Create a shortcut manually."
        continue
    }
    $destination = Join-Path $outputDir "$app.lnk"
    if ($source.FullName -eq $destination) { Write-Warning "Source equals destination: $app"; continue }
    if ((Test-Path -LiteralPath $destination) -and -not $Overwrite) {
        Write-Host "[SKIPPED] $destination (use -Overwrite to refresh)" -ForegroundColor Yellow
        continue
    }
    # Copy the existing link before setting the icon; do not rewrite originals.
    Copy-Item -LiteralPath $source.FullName -Destination $destination -Force:$Overwrite
    $link = $shell.CreateShortcut($destination)
    $link.IconLocation = "$icon,0"
    $link.Save()
    Write-Host "[OK] $app <- $($source.FullName)" -ForegroundColor Green
}
Write-Host "KB7 shortcuts: $outputDir"
