# Toggles the hidden PoE2 setting that applies your item filter inside the
# Ritual rewards window (apply_item_filter_to_ritual in poe2_production_Config.ini).
#
# Usage:
#   .\_toggle-ritual-filter.ps1           # flip it (on -> off, off -> on)
#   .\_toggle-ritual-filter.ps1 -On       # force on
#   .\_toggle-ritual-filter.ps1 -Off      # force off
#   .\_toggle-ritual-filter.ps1 -Status   # just report the current value
#
# The game must be CLOSED when toggling - it overwrites this file on exit.
# Windows PowerShell 5.1 compatible. Preserves the file's encoding byte-for-byte
# apart from the one changed value.

param(
	[switch]$On,
	[switch]$Off,
	[switch]$Status
)

$ErrorActionPreference = 'Stop'

if ($On -and $Off) { Write-Error 'Pick one of -On / -Off, not both.'; exit 1 }

# GetFolderPath follows OneDrive-redirected Documents folders correctly
$config = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2\poe2_production_Config.ini'
if (-not (Test-Path $config)) {
	Write-Error "Config not found: $config`nStart the game once so it creates its config, then re-run."
	exit 1
}

$bytes  = [System.IO.File]::ReadAllBytes($config)
$hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
if ($hasBom) { $bytes = $bytes[3..($bytes.Length - 1)] }
$text = [System.Text.Encoding]::UTF8.GetString($bytes)

$m = [regex]::Match($text, '(?m)^apply_item_filter_to_ritual=(true|false)\r?$')
if (-not $m.Success) {
	Write-Error "apply_item_filter_to_ritual not found in the config.`nStart the game, change any option so it rewrites the file, quit, and re-run this script."
	exit 1
}
$current = $m.Groups[1].Value

if ($Status) {
	Write-Host ("apply_item_filter_to_ritual = {0}" -f $current)
	exit 0
}

# Refuse to write while the game is up - it would overwrite the change on exit
$game = Get-Process -Name 'PathOfExile*' -ErrorAction SilentlyContinue
if ($game) {
	Write-Error ("Path of Exile 2 is running ({0}). Close it first - the game overwrites its config on exit." -f (($game | Select-Object -ExpandProperty Name -Unique) -join ', '))
	exit 1
}

if ($On)      { $new = 'true' }
elseif ($Off) { $new = 'false' }
elseif ($current -eq 'true') { $new = 'false' }
else          { $new = 'true' }

if ($new -eq $current) {
	Write-Host ("Already {0}, nothing to do." -f $current)
	exit 0
}

Copy-Item $config "$config.bak-ritual" -Force
$text = $text.Substring(0, $m.Groups[1].Index) + $new + $text.Substring($m.Groups[1].Index + $m.Groups[1].Length)

# Write back with the same encoding the game used (UTF-8, BOM preserved if present)
$enc = New-Object System.Text.UTF8Encoding($hasBom)
[System.IO.File]::WriteAllText($config, $text, $enc)

Write-Host ("apply_item_filter_to_ritual: {0} -> {1}" -f $current, $new)
Write-Host "Backup saved as poe2_production_Config.ini.bak-ritual"
Write-Host "Takes effect next time you launch the game."
