#!/usr/bin/env bash
# The checks that CI runs. Add the lint, test and build commands of this project at the end.
set -euo pipefail
cd "$(dirname "$0")"

scripts=$(git -c core.quotePath=false ls-files '*.sh')
while IFS= read -r script; do
  # The list still has a script that you deleted and did not commit yet.
  [ ! -f "$script" ] || shellcheck "$script"
done <<<"$scripts"

./.github/check-readme.sh
