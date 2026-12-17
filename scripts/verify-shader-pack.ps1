<#
.SYNOPSIS
Checks staged shader bytes against the launcher's pinned release fingerprint.
.PARAMETER ShaderDir
The shader-replace directory in the staged release, after retired files have been filtered.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ShaderDir
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '..\launcher\src-tauri\src\pcsetup.rs'
$pins = [regex]::Matches([IO.File]::ReadAllText($source),
    '(?m)^const SHADER_PACK_SHA256: &str = "([a-f0-9]{64})";\s*$')
if ($pins.Count -ne 1) { throw 'Expected exactly one SHADER_PACK_SHA256 release pin in pcsetup.rs.' }
$expected = $pins[0].Groups[1].Value
$root = Get-Item -LiteralPath $ShaderDir -Force
if (-not $root.PSIsContainer -or ($root.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw "Expected a regular shader folder at '$ShaderDir'."
}

# Use ordinal ordering and forward slashes to match Rust's bundled_names().
$names = [Collections.Generic.List[string]]::new()
foreach ($item in Get-ChildItem -LiteralPath $root.FullName -Force) {
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Unexpected link in shader pack: $($item.Name)"
    }
    if ($item.PSIsContainer) {
        if ($item.Name -cne 'nvidia-od') { throw "Unexpected shader folder: $($item.Name)" }
        foreach ($file in Get-ChildItem -LiteralPath $item.FullName -Force) {
            if ($file.PSIsContainer -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw "Unexpected shader entry: $($file.Name)"
            }
            $names.Add("nvidia-od/$($file.Name)")
        }
    } else {
        $names.Add($item.Name)
    }
}
$names.Sort([StringComparer]::Ordinal)
$pack = [IO.MemoryStream]::new()
$sha = [Security.Cryptography.SHA256]::Create()
try {
    foreach ($name in $names) {
        $path = Join-Path $root.FullName $name
        $stream = [IO.File]::OpenRead($path)
        try {
            if ($stream.Length -lt 1 -or $stream.Length -gt 16MB) { throw "Invalid size for $name" }
            $digest = $sha.ComputeHash($stream)
        } finally {
            $stream.Dispose()
        }
        $bytes = [Text.Encoding]::UTF8.GetBytes($name)
        $pack.Write($bytes, 0, $bytes.Length)
        $pack.WriteByte(0)
        $pack.Write($digest, 0, $digest.Length)
    }
    $pack.Position = 0
    $actual = [BitConverter]::ToString($sha.ComputeHash($pack)).Replace('-', '').ToLowerInvariant()
} finally {
    $sha.Dispose()
    $pack.Dispose()
}
if ($actual -cne $expected) {
    throw "Shader pack mismatch ($($names.Count) files): $actual, expected $expected. Check the release DXC, file set and sidecar line endings before updating the pin."
}
Write-Host "Verified $($names.Count) release shaders: $actual"
