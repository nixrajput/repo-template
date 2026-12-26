#!/usr/bin/env bash
# Prints the staged changes in the form of rust.patch. After each @@, it names the job, the step or the heading.
set -euo pipefail
cd "$(dirname "$0")/.."

show() {
  GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null git \
    -c core.attributesFile=.init/attributes \
    -c diff.yaml.xfuncname='^(  [a-z-]+:|[a-z-]+:.*|      - name: .*)$' \
    diff --cached --no-renames --no-color --no-ext-diff --full-index --src-prefix=a/ --dst-prefix=b/ "$@"
}

show -U3 -- . ':!.init' ':!.github/workflows'
# One line of context keeps the pinned actions out, so an update of an action cannot break the patch.
show -U1 -- .github/workflows
