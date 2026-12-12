$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
& (Join-Path $PSScriptRoot 'build_web.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Web build failed.' }
firebase deploy --only hosting
