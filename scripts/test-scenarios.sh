#!/usr/bin/env bash
# scripts/test-scenarios.sh
# Thin wrapper: forwards every argument to scripts/test_scenarios.dart via
# dart. Run from anywhere; exit code is the runner's. See --help for the
# scenarios and options.
#
#   ./scripts/test-scenarios.sh                 # everything, fast
#   ./scripts/test-scenarios.sh server          # one project
#   ./scripts/test-scenarios.sh server --pg sensitive

set -u

if ! command -v dart >/dev/null 2>&1; then
  echo "dart was not found on PATH. Install the Flutter SDK (it includes Dart)." >&2
  exit 127
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec dart "$repo_root/scripts/test_scenarios.dart" "$@"