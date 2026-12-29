# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [string]$Source = (Join-Path $env:ProgramFiles 'Turtle Beach Swarm II\Data\Devices\COMMAND_KB7\COMMAND_KB7.dll'),
    [string]$Output = (Join-Path (Get-Location) 'COMMAND_KB7-v4-MAX-NoLabel.dll')
)
$ErrorActionPreference = 'Stop'
$originalHash = '298492026B7B6E8FCAD4EE2551CD5E7AEDEAB1B6AC8C6ABDDCB0EB94C25C7055'
$patchedHash = '99870030BA3665BA8520DCE7019961F2DDDBD2EB687533544D830AFD11162F20'
$sourcePath = (Resolve-Path -LiteralPath $Source).ProviderPath
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
if ($sourcePath -eq $outputPath) { throw 'Source and output must be different files.' }
if (Test-Path -LiteralPath $outputPath) { throw "Output already exists: $outputPath" }
$bytes = [IO.File]::ReadAllBytes($sourcePath)
$sha = [Security.Cryptography.SHA256]::Create()
try {
    function Get-BytesHash([byte[]]$Data) {
        return [BitConverter]::ToString($sha.ComputeHash($Data)).Replace('-', '')
    }
    $actual = Get-BytesHash $bytes
    if ($actual -eq $patchedHash) { throw 'This file already contains the V4 patch.' }
    if ($actual -ne $originalHash) {
        throw "Unsupported source DLL (SHA-256: $actual). No file was modified."
    }
    function Set-PatchBytes([int]$Offset, [byte[]]$Expected, [byte[]]$Replacement) {
        if ($Expected.Length -ne $Replacement.Length) { throw 'Patch lengths differ.' }
        for ($i = 0; $i -lt $Expected.Length; $i++) {
            if ($bytes[$Offset + $i] -ne $Expected[$i]) {
                throw ("Unexpected byte at offset 0x{0:X}" -f ($Offset + $i))
            }
        }
        [Array]::Copy($Replacement, 0, $bytes, $Offset, $Replacement.Length)
    }
    # Prefer the existing high-resolution shell image extraction path.
    Set-PatchBytes 0x23015D ([byte[]](0x75)) ([byte[]](0xEB))
    # Render at 100% instead of 55% of the icon canvas.
    Set-PatchBytes 0x37E438 ([BitConverter]::GetBytes([double]0.55)) ([BitConverter]::GetBytes([double]1.0))
    # Skip the ten-pixel upward image shift.
    Set-PatchBytes 0x2A4F00 ([byte[]](0xFF,0x15,0x4A,0x20,0x09,0x00)) ([byte[]](0xE9,0x6F,0x00,0x00,0x00,0x90))
    # Clear the custom shortcut label.
    Set-PatchBytes 0x273141 ([byte[]](0xFF,0x15,0xF1,0x27,0x0C,0x00)) ([byte[]](0xC6,0x01,0x00,0x90,0x90,0x90))
    if ((Get-BytesHash $bytes) -ne $patchedHash) { throw 'Output hash verification failed.' }
    # CreateNew ensures no existing file is overwritten.
    $stream = [IO.File]::Open($outputPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
    try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
    if ((Get-FileHash -LiteralPath $outputPath -Algorithm SHA256).Hash -ne $patchedHash) {
        throw 'Written output hash verification failed. Do not install.'
    }
    Write-Host "V4 generated: $outputPath" -ForegroundColor Green
    Write-Host "SHA-256: $patchedHash"
    Write-Host 'The installed DLL has not been changed.'
} finally { $sha.Dispose() }
