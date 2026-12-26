#!/usr/bin/env bash
# Sets up a new repo: adds the files of the language, fills in the placeholders, then deletes itself.
set -euo pipefail
cd "$(dirname "$0")"

if [ $# -eq 3 ]; then
  lang=rust
elif [ $# -eq 5 ] && [ "$4" = --lang ]; then
  lang=$5
else
  echo "usage: ./init.sh <repo name> <one-line description> <contact email> [--lang rust|none]" >&2
  exit 2
fi

refuse() {
  echo "init.sh: $1. No file has changed." >&2
  exit 2
}

# The full list of placeholders. FILL_REPO fills in {{REPO}}, and so on.
export FILL_REPO=$1 FILL_DESCRIPTION=$2 FILL_EMAIL=$3
FILL_YEAR=$(date +%Y)
FILL_CRATE=${FILL_REPO//./-}
FILL_TOML_DESCRIPTION=$(printf '%s' "$FILL_DESCRIPTION" | LC_ALL=C sed 's/[\"]/\\&/g')
FILL_INSTALL_ACTION=
export FILL_YEAR FILL_CRATE FILL_TOML_DESCRIPTION FILL_INSTALL_ACTION
placeholders=(REPO DESCRIPTION EMAIL YEAR CRATE TOML_DESCRIPTION INSTALL_ACTION)

[[ $FILL_REPO =~ ^[A-Za-z0-9._-]+$ && ! $FILL_REPO =~ ^\.+$ ]] || refuse "'$FILL_REPO' is not a GitHub repo name"
[[ $FILL_DESCRIPTION =~ [^[:space:]] && ! $FILL_DESCRIPTION =~ [[:cntrl:]] ]] || refuse "the description must be one line of text"
[[ $FILL_DESCRIPTION != *'{{'* ]] || refuse "the description must not contain {{"
[[ $FILL_EMAIL =~ ^[^@[:space:]\<\>{}]+@[^@[:space:]\<\>{}]+$ ]] || refuse "'$FILL_EMAIL' is not an email address"

case $lang in
  none) ;;
  rust)
    case $FILL_CRATE in
      [!A-Za-z_]* | build | deps | examples | incremental)
        refuse "Cargo does not accept the package name '$FILL_CRATE'. Use another repo name or --lang none"
        ;;
    esac
    # Dependabot updates the pin in template.yml. CI of the new repo uses the same one.
    workflow=.github/workflows/template.yml
    [ -f "$workflow" ] || refuse "$workflow is missing. It holds the version of taiki-e/install-action"
    FILL_INSTALL_ACTION=$(sed -nE 's/^ *(- )?uses: (taiki-e\/install-action@[0-9a-f]{40} # v[0-9.]+)$/\2/p' "$workflow")
    [[ -n $FILL_INSTALL_ACTION && $FILL_INSTALL_ACTION != *$'\n'* ]] ||
      refuse "$workflow must have exactly one line 'uses: taiki-e/install-action@<commit> # <version>'"
    # In a subfolder of another repo, `git apply` skips every file and reports success.
    [ -z "$(git rev-parse --show-prefix 2>/dev/null)" ] || refuse "this folder is not the top folder of its Git repo"
    git apply --check .init/rust.patch || refuse "the Rust files do not fit, see the lines above"
    ;;
  *) refuse "the language must be rust or none, not '$lang'" ;;
esac

known=$(IFS='|' && echo "${placeholders[*]}")
unknown=$(grep -rnoE --exclude-dir=.git --exclude-dir=.init --exclude=init.sh '\{\{[A-Z][A-Z0-9_]*\}\}' . | grep -vE "\{\{($known)\}\}$" || true)
[ -z "$unknown" ] || refuse "these files hold a placeholder that init.sh does not know:"$'\n'"$unknown"$'\n'"Remove it, or move the file away"

with_placeholders() {
  grep -rlE --exclude-dir=.git --exclude=init.sh '\{\{[A-Z][A-Z0-9_]*\}\}' . || [ $? -eq 1 ]
}

# Replaces every placeholder in the file $1. It uses no pattern replacement, so no character in a value is special.
fill() {
  local LC_ALL=C name value mark rest text
  # The dot keeps the empty lines at the end of the file.
  text=$(cat "$1" && echo .)
  text=${text%.}
  for name in "${placeholders[@]}"; do
    value=FILL_$name
    value=${!value}
    mark="{{$name}}"
    rest=$text
    text=
    while [[ $rest == *"$mark"* ]]; do
      text+=${rest%%"$mark"*}$value
      rest=${rest#*"$mark"}
    done
    text+=$rest
  done
  printf '%s' "$text" >"$1"
}

start_again() {
  echo "init.sh stopped before the end, so some files may already hold the new text. To start again:" >&2
  if git cat-file -e HEAD:./init.sh 2>/dev/null; then
    printf '  1. Run: cd %q\n     Then run: git restore .\n' "$PWD" >&2
    echo "     CAUTION: This also discards your other uncommitted changes." >&2
    [ "$lang" = none ] || echo "     Then run: rm -f Cargo.toml Cargo.lock deny.toml rust-toolchain.toml src/main.rs" >&2
  else
    echo "  1. Replace the folder $PWD with a new copy of the template. Git has no commit here that could restore the files." >&2
  fi
  echo "  2. Fix the problem above, then run init.sh again." >&2
}
trap start_again EXIT

[ "$lang" = none ] || git apply --whitespace=nowarn .init/rust.patch
rm -rf .init .github/workflows/template.yml

files=$(with_placeholders)
while IFS= read -r file; do
  fill "$file"
done <<<"$files"

left=$(with_placeholders)
if [ -n "$left" ]; then
  echo "init.sh: these files still hold a placeholder:" >&2
  echo "$left" >&2
  exit 1
fi

rm init.sh
trap - EXIT
echo "$FILL_REPO is ready. Review the changes, then commit them."
