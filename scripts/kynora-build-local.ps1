# SPDX-License-Identifier: AGPL-3.0-or-later
param([string]$BuildRoot = 'E:\KYNORA-BUILD', [string]$FFmpegDir = $env:FFMPEG_DIR)
$ErrorActionPreference = 'Stop'
if (-not $FFmpegDir) { throw 'Set FFMPEG_DIR to the LGPL shared FFmpeg development package.' }
$ff = Join-Path $FFmpegDir 'bin\ffmpeg.exe'
if (!(Test-Path $ff)) { throw 'FFmpeg executable missing' }
$config = (& $ff -buildconf 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0 -or $config -match '--enable-(gpl|nonfree)' -or $config -notmatch '--enable-shared') { throw 'Expected LGPL shared FFmpeg build' }
foreach ($cmd in @('cargo','rustc','cmake')) { Get-Command $cmd -ErrorAction Stop | Out-Null }
$env:FFMPEG_DIR = $FFmpegDir
$env:PATH = (Join-Path $FFmpegDir 'bin') + ';' + $env:PATH
$env:CARGO_TARGET_DIR = Join-Path $BuildRoot 'editor-target'
$env:CARGO_BUILD_JOBS = '2'
$env:TEMP = Join-Path $BuildRoot 'temp'
$env:TMP = $env:TEMP
$logs = Join-Path $BuildRoot 'logs'
New-Item -ItemType Directory -Force $env:TEMP,$logs | Out-Null
Push-Location (Join-Path $PSScriptRoot '..\src')
try {
  cargo check --locked -p concat 2>&1 | Tee-Object -FilePath (Join-Path $logs 'editor-check.log')
  if ($LASTEXITCODE -ne 0) { throw 'Editor check failed' }
} finally { Pop-Location }
