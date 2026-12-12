$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
if (-not (Test-Path '.env.json')) { throw 'Missing .env.json. Copy the example config and fill in SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.' }
flutter run -d chrome --dart-define-from-file=.env.json @args
