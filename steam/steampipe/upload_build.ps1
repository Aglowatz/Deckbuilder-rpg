<#
.SYNOPSIS
  Uploads the prepared build of The Wayward Path to Steam with steamcmd. YOU run this; nothing else does.

.DESCRIPTION
  1. Fills in the two .vdf templates beside this script with your App ID and Depot ID (into steam\steampipe\_generated\).
  2. Checks the content folder (the exe and the pck are there; no .bat, no README, no steam_appid.txt).
  3. Starts steamcmd with your Steam account NAME only. steamcmd itself then asks for your password and your Steam Guard
     code in its own window. This script never sees, asks for or stores either of them.
  4. steamcmd uploads the build. It does NOT go live: you set it live on the Builds page in Steamworks.

  Run it with -Preview first: steamcmd then checks everything and uploads nothing.

.EXAMPLE
  .\upload_build.ps1 -AppId 1234560 -DepotId 1234561 -SteamUser my_build_account -Preview
  .\upload_build.ps1 -AppId 1234560 -DepotId 1234561 -SteamUser my_build_account -Desc "1.0.0 first upload"
#>
param(
    [Parameter(Mandatory = $true)][string]$AppId,
    [Parameter(Mandatory = $true)][string]$DepotId,
    [Parameter(Mandatory = $true)][string]$SteamUser,
    [string]$Desc = "The Wayward Path 1.0.0",
    [string]$ContentRoot = "",
    [string]$SteamCmd = "",
    [switch]$Preview
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path (Join-Path $here "..\..")).Path

function Stop-With([string]$message) {
    Write-Host ""
    Write-Host "STOPPED: $message" -ForegroundColor Red
    exit 1
}

# --- the ids must be real numbers, not the placeholders ---
if ($AppId -notmatch '^\d+$') { Stop-With "AppId must be the number from Steamworks (got '$AppId')." }
if ($DepotId -notmatch '^\d+$') { Stop-With "DepotId must be the number from the Depots page in Steamworks (got '$DepotId')." }
if ($SteamUser -match '\s' -or $SteamUser.Length -lt 2) { Stop-With "SteamUser must be your Steam account name (the login name, not the display name)." }

# --- the content folder ---
if ($ContentRoot -eq "") { $ContentRoot = Join-Path $repo "builds\steam_content" }
if (-not (Test-Path $ContentRoot)) { Stop-With "The content folder '$ContentRoot' does not exist. Run:  bash steam/tools/prepare_steam_build.sh" }
$ContentRoot = (Resolve-Path $ContentRoot).Path
foreach ($needed in @("TheWaywardPath.exe", "TheWaywardPath.pck")) {
    if (-not (Test-Path (Join-Path $ContentRoot $needed))) { Stop-With "'$needed' is missing from $ContentRoot." }
}
$unwanted = @(Get-ChildItem -Path $ContentRoot -Recurse -File | Where-Object { $_.Name -like "*.bat" -or $_.Name -like "README*" -or $_.Name -eq "steam_appid.txt" })
if ($unwanted.Count -gt 0) { Stop-With ("These files should not ship on Steam: " + (($unwanted | ForEach-Object { $_.Name }) -join ", ") + ". Run prepare_steam_build.sh again.") }
$files = @(Get-ChildItem -Path $ContentRoot -Recurse -File)
$megabytes = [math]::Round((($files | Measure-Object -Property Length -Sum).Sum) / 1MB)

# --- steamcmd ---
if ($SteamCmd -eq "") {
    $found = Get-Command steamcmd.exe -ErrorAction SilentlyContinue
    if ($found) { $SteamCmd = $found.Source }
    elseif (Test-Path "C:\steamcmd\steamcmd.exe") { $SteamCmd = "C:\steamcmd\steamcmd.exe" }
    elseif (Test-Path "C:\Tools\steamcmd\steamcmd.exe") { $SteamCmd = "C:\Tools\steamcmd\steamcmd.exe" }
}
if ($SteamCmd -eq "" -or -not (Test-Path $SteamCmd)) {
    Stop-With "steamcmd.exe was not found. Download it from Valve (see README.md here), unzip it to C:\steamcmd, or pass -SteamCmd <path>."
}

# --- fill in the templates ---
$generated = Join-Path $here "_generated"
$output = Join-Path $repo "builds\steam_output"
New-Item -ItemType Directory -Force -Path $generated | Out-Null
New-Item -ItemType Directory -Force -Path $output | Out-Null
$previewValue = "0"
if ($Preview) { $previewValue = "1" }
$safeDesc = $Desc -replace '"', "'"

$app = Get-Content -Raw (Join-Path $here "app_build_APPID.vdf")
$app = $app.Replace("<APPID>", $AppId).Replace("<DEPOTID>", $DepotId).Replace("<DESC>", $safeDesc).Replace("<PREVIEW>", $previewValue)
$app = $app.Replace("<CONTENT_ROOT>", $ContentRoot.Replace("\", "\\")).Replace("<BUILD_OUTPUT>", $output.Replace("\", "\\"))
$depot = (Get-Content -Raw (Join-Path $here "depot_build_DEPOTID.vdf")).Replace("<DEPOTID>", $DepotId)
if ($app -match '<[A-Z_]+>' -or $depot -match '<[A-Z_]+>') { Stop-With "A placeholder was left unfilled in the generated scripts." }

$appFile = Join-Path $generated "app_build_$AppId.vdf"
$depotFile = Join-Path $generated "depot_build_$DepotId.vdf"
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($appFile, $app, $utf8)
[System.IO.File]::WriteAllText($depotFile, $depot, $utf8)

# --- say what is about to happen, and ask ---
Write-Host ""
Write-Host "The Wayward Path - upload to Steam"
Write-Host "  App ID        $AppId"
Write-Host "  Depot ID      $DepotId"
Write-Host "  Content       $ContentRoot  ($($files.Count) files, $megabytes MB)"
Write-Host "  Description   $safeDesc"
Write-Host "  Steam account $SteamUser"
if ($Preview) { Write-Host "  PREVIEW: steamcmd checks the build and uploads NOTHING." -ForegroundColor Yellow }
else { Write-Host "  This UPLOADS the build to Steam. It does not make it live." -ForegroundColor Yellow }
Write-Host ""
$answer = Read-Host "Type YES to go on"
if ($answer -ne "YES") { Write-Host "Nothing was done."; exit 0 }

Write-Host ""
Write-Host "steamcmd will now ask for your password and your Steam Guard code. They go to steamcmd only."
& $SteamCmd +login $SteamUser +run_app_build $appFile +quit
$code = $LASTEXITCODE
Write-Host ""
if ($code -eq 0) {
    if ($Preview) { Write-Host "Preview finished. Logs: $output" -ForegroundColor Green }
    else { Write-Host "Upload finished. Next: Steamworks > your app > SteamPipe > Builds, and set the new build live on the branch you want." -ForegroundColor Green }
}
else {
    Write-Host "steamcmd ended with code $code. Logs: $output" -ForegroundColor Red
}
exit $code
