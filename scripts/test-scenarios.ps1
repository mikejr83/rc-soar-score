# scripts/test-scenarios.ps1
# Thin wrapper: forwards every argument to scripts/test_scenarios.dart via
# dart. Run from anywhere; exit code is the runner's. See --help for the
# scenarios and options.
#
#   ./scripts/test-scenarios.ps1                 # everything, fast
#   ./scripts/test-scenarios.ps1 server          # one project
#   ./scripts/test-scenarios.ps1 server --pg sensitive

if (-not (Get-Command dart -ErrorAction SilentlyContinue)) {
    Write-Host 'dart was not found on PATH. Install the Flutter SDK (it includes Dart).' -ForegroundColor Red
    exit 127
}

$runner = Join-Path $PSScriptRoot 'test_scenarios.dart'
& dart $runner @args
exit $LASTEXITCODE