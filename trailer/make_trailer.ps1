<#
.SYNOPSIS
  One command: an edit file in, a trailer out.

.DESCRIPTION
  trailer\make_trailer.ps1 -Edit trailer\edits\v1_story_75s.json [-Formats steam,square,vertical]

  1. checks free disk space, Node, ffmpeg and Godot;
  2. films the shots the edit uses that are missing or changed (one Godot at a time, in its own user-data folder:
     your saves are never read or written, and their hash is compared before and after);
  3. renders with Remotion (1920x1080, plus 1080x1080 and 1080x1920 when asked);
  4. writes builds\trailers\<edit>_<date>.mp4, a contact sheet (one frame per shot) and a short log.

  How to change a caption, swap a shot, add a shot or change the music: trailer\README.md.

.PARAMETER Edit
  The edit file, for example trailer\edits\v1_story_75s.json.
.PARAMETER Formats
  steam (1920x1080), square (1080x1080), vertical (1080x1920). Default: steam.
.PARAMETER Keep
  Use the film already on disk even if a shot's entry or the game changed since (a quick re-render after a caption edit
  never needs this: captions don't change a shot).
.PARAMETER Refilm
  Shot ids to film again whatever the cache says.
.PARAMETER NoCapture
  Never start Godot; fail if a shot has no film.
.PARAMETER Animatic
  A draft without filming: a shot that has no film is shown as its preview pictures (two a second, silent), and the
  file is named _ANIMATIC and labelled on screen. For judging order, lengths and captions; never a trailer.
#>
param(
  [Parameter(Mandatory = $true)][string]$Edit,
  [string[]]$Formats = @('steam'),
  [switch]$Keep,
  [string[]]$Refilm = @(),
  [switch]$NoCapture,
  [switch]$Animatic
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Fail([string]$message) { Write-Host "make_trailer: $message" -ForegroundColor Red; exit 2 }

if (-not (Test-Path $Edit)) { Fail "no edit file at $Edit" }
if (Test-Path (Join-Path $root 'STOP_OVERNIGHT')) { Fail 'STOP_OVERNIGHT is set: delete that file to run' }

# Node (20.6 or newer runs the scripts; 22.18+ / 24 runs the shared TypeScript as it is)
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) { Fail 'Node.js is not installed (https://nodejs.org, the LTS version)' }
$nodeVersion = [version]((& node --version).TrimStart('v'))
if ($nodeVersion -lt [version]'22.18.0') { Fail "Node $nodeVersion is too old: install Node 24 (LTS)" }
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { Fail 'ffmpeg is not on the PATH (winget install Gyan.FFmpeg)' }
$godot = if ($env:GODOT) { $env:GODOT } else { 'C:\Tools\Godot\Godot_v4.7.2-stable_win64.exe' }
if (-not $NoCapture -and -not $Animatic -and -not (Test-Path $godot)) { Fail "Godot is not at $godot (set the GODOT environment variable to its path)" }

# Free space: a render needs a few GB; filming is refused under 25 GB by the capture step itself
$drive = Get-PSDrive -Name $root.Substring(0, 1)
$freeGb = [math]::Round($drive.Free / 1GB, 1)
Write-Host "make_trailer: $freeGb GB free on $($drive.Name):, Node $nodeVersion"
if ($freeGb -lt 4) { Fail "only $freeGb GB free: a render needs at least 4 GB" }

# The edit's packages (pinned in package-lock.json), once
$remotion = Join-Path $PSScriptRoot 'remotion'
if (-not (Test-Path (Join-Path $remotion 'node_modules\remotion'))) {
  Write-Host 'make_trailer: installing the edit''s packages (npm ci, once) ...'
  Push-Location $remotion
  & npm ci --no-audit --no-fund
  $code = $LASTEXITCODE
  Pop-Location
  if ($code -ne 0) { Fail 'npm ci failed' }
}

$arguments = @((Join-Path $PSScriptRoot 'scripts\render.mjs'), "--edit=$Edit", "--formats=$($Formats -join ',')")
if ($Keep) { $arguments += '--keep' }
if ($NoCapture) { $arguments += '--no-capture' }
if ($Animatic) { $arguments += '--animatic' }
if ($Refilm.Count -gt 0) { $arguments += "--refilm=$($Refilm -join ',')" }
& node @arguments
exit $LASTEXITCODE
