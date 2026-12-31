#!/bin/bash
# Scores one finished run. Needs network access, to fetch Stryker.
# Usage: score.sh <workspace of the run> <empty output folder>
# Run the eval with --keep-temp; the workspace is <kept temp>/home/cwd.
# It runs the code in that workspace, so use it on your own eval runs only.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
workspace=$(cd "$1" && pwd)
mkdir -p "$2/hidden" "$2/mutation"
out=$(cd "$2" && pwd)
cp -r "$workspace"/. "$out/hidden/"
cp -r "$workspace"/. "$out/mutation/"

echo "Hidden tests against the code:"
cp "$here/hidden.test.ts" "$out/hidden/src/"
(cd "$out/hidden" && node --no-warnings --experimental-strip-types --test --test-reporter=tap src/hidden.test.ts) |
  grep -E '^not ok|^# (pass|fail) ' || true

echo "Mutation testing of the tests that the run wrote:"
cd "$out/mutation"
cat > stryker.config.json <<X
{
  "testRunner": "command",
  "commandRunner": { "command": "node --no-warnings --experimental-strip-types --test --test-timeout=8000 'src/**/*.test.ts'" },
  "mutate": ["src/send.ts", "src/errors.ts"],
  "reporters": ["clear-text"],
  "concurrency": 2,
  "timeoutMS": 4000
}
X
npx --yes --package @stryker-mutator/core@10.3.0 stryker run stryker.config.json
