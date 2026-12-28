#!/usr/bin/env bash
# Runs init.sh on copies of this repo. It needs rustup, cargo-deny and ShellCheck. init.sh deletes this folder.
set -euo pipefail
cd "$(dirname "$0")/.."

template=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export CARGO_TARGET_DIR=${CARGO_TARGET_DIR:-$work/target}
# shellcheck disable=SC2016 # nothing here may expand
strange='A & B / C \ D \1 "E" '\''F'\'' $G ${H} `I` $(J) %s * [k] | é'

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

commit_all() {
  git add -A
  git -c user.name=test -c user.email=dev@example.test commit -qm test
}

fresh_copy() {
  rm -rf "$work/repo"
  cp -R "$template" "$work/repo"
  cd "$work/repo"
  rm -rf .git target
  git init -q -b main
  commit_all
}

refuses() {
  if ./init.sh "$@" >"$work/log" 2>&1; then fail "init.sh accepts: $*"; fi
  [ -z "$(git status --porcelain)" ] || fail "init.sh changed a file before it refused: $*"
}

# Changes the README with the awk program $2. The guard must then fail and print $1.
guard_fails() {
  awk "$2" "$work/readme" >README.md
  if ./.github/check-readme.sh >"$work/log" 2>&1; then fail "the README guard misses: $1"; fi
  grep -qF -- "$1" "$work/log" || fail "the README guard does not print '$1':"$'\n'"$(cat "$work/log")"
}

# Changes the README with the awk program $2. The guard must then pass.
guard_passes() {
  awk "$2" "$work/readme" >README.md
  ./.github/check-readme.sh || fail "the README guard rejects $1"
}

# Runs in the repo my.tool that init.sh made.
# shellcheck disable=SC2016 # nothing in the awk programs may expand
readme_guard() {
  ./.github/check-readme.sh || fail "the README guard fails on a new repo"
  if grep -rnE --exclude-dir=.git '\{\{[A-Z][A-Z0-9_]*\}\}' .; then fail "a placeholder is left"; fi
  cp README.md "$work/readme"
  guard_fails '< [Extra](#extra)' '{ print } END { print "## Extra" }'
  guard_fails '< [License](#license-1)' '{ print } END { print "## License" }'
  guard_fails '> [Ghost](#ghost)' '{ print } /^- \[Connect\]/ { print "- [Ghost](#ghost)" }'
  guard_fails 'Contents and the headings differ' '/^- \[Contributors\]/ { held = $0; next } { print } /^- \[License\]/ { print held }'
  guard_fails '> ghost' '{ print } END { print "[ghost]: https://example.test" }'
  guard_fails '< nowhere' '{ print } END { print "See [this][nowhere]." }'
  guard_fails '> [my.tool](#my-tool)' '/^- \[Contents\]/ { print "- [my.tool](#my-tool)" } { print }'
  guard_fails '#contribute' '/&middot;/ { sub(/#contributing\)/, "#contribute)") } { print }'
  guard_passes 'the title in Contents' '/^- \[Contents\]/ { print "- [my.tool](#mytool)" } { print }'
  guard_passes '"Table of Contents"' '{ sub(/^## Contents$/, "## Table of Contents"); sub(/^- \[Contents\]\(#contents\)/, "- [Table of Contents](#table-of-contents)"); print }'
  guard_passes 'trailing spaces, tabs and CR' '{ print $0 " \t\r" }'
  guard_passes '"*" bullets' '{ sub(/^- \[/, "* ["); sub(/^  - \[/, "  * ["); print }'
  guard_passes 'a fenced block' '{ print } END { print "````\n```\n## In a fence [a][b]\n```\n````\n~~~\n## In a fence [c](#d)\n~~~" }'
  guard_passes 'a comment' '{ sub(/^## License$/, "## License <!-- [a][b] -->"); print } END { print "<!-- ## Hidden [c](#d) -->\n<!--\n## Hidden [e][f]\n-->" }'
  cp "$work/readme" README.md
}

# With one place for each part, `git apply` cannot choose a wrong one.
one_place() {
  [ -n "$old" ] || return 0
  local text rest
  text=$'\n'$(cat "$file")$'\n'
  rest=${text#*$'\n'"$old"}
  [ "$rest" != "$text" ] || fail "$file: this part of rust.patch does not fit:"$'\n'"$old"
  # The search goes on at the last line break, because the next part can start there.
  [[ $'\n'$rest != *$'\n'"$old"* ]] || fail "$file: this part of rust.patch fits in two places:"$'\n'"$old"
  old=
}

places() {
  sed -n '/^diff --git /,$p' | sed -E '/^index /d; s/^@@ [^@]* @@/@@/'
}

# Stands in for GitHub, which has the tag $TAG. With TAG=down, the call fails.
mkdir "$work/bin"
cat >"$work/bin/gh" <<'EOF'
#!/usr/bin/env bash
[ "$1 $2 $3" = "api repos/nixrajput/name/git/matching-refs/tags/v --jq" ] && [ "$TAG" != down ] || exit 1
jq -nr --arg tag "$TAG" '[$tag | select(startswith("v")) | {ref: "refs/tags/\(.)"}] | '"$4"
EOF
chmod +x "$work/bin/gh"

# On the base branch, in the PR, changed file, tag on GitHub, result. Users receive README.md, but not AGENTS.md.
version_cases='0.0.0 0.0.0 README.md none passes
0.1.0 0.1.0 README.md none passes
0.1.0 0.1.0 README.md very-old passes
0.1.0 0.0.9 README.md none fails
0.1.0 0.2.0 README.md none passes
0.1.0 0.1.0 README.md v0.1.0 fails
0.1.0 0.1.0 AGENTS.md v0.1.0 passes
0.1.0 0.0.9 README.md v0.1.0 fails
0.1.0 0.2.0 README.md v0.1.0 passes
0.1.0 0.1.0 README.md down fails'

# Runs the script of version-check.yml as GitHub does. The file $1 holds the text $2, with the version in place of X.
version_check() {
  local workflow=.github/workflows/version-check.yml base version changed tag expected result
  # shellcheck disable=SC2016 # GitHub fills this in
  grep -qxF '          GH_TOKEN: ${{ github.token }}' $workflow || fail "version-check.yml gives gh no token"
  sed '1,/^        run: |$/d; s/^          //' $workflow >"$work/version-check.sh"
  while read -r base version changed tag expected; do
    rm -rf "$work/pr"
    git init -q -b main "$work/pr"
    cd "$work/pr"
    echo "${2/X/$base}" >"$1"
    commit_all
    echo "${2/X/$version}" >"$1"
    echo text >"$changed"
    commit_all
    result=passes
    PATH=$work/bin:$PATH TAG=$tag GITHUB_REPOSITORY=nixrajput/name BASE=HEAD~1 \
      bash -e "$work/version-check.sh" >"$work/log" 2>&1 || result=fails
    [ $result = "$expected" ] ||
      fail "from $base to $version with $changed and the tag $tag, the version check $result:"$'\n'"$(cat "$work/log")"
  done <<<"$version_cases"
}

echo "== each part of rust.patch is in the right place"
fresh_copy
file=''
old=''
while IFS= read -r line; do
  case $line in
    'diff --git '* | '@@ '*) one_place ;;
    '--- /dev/null') file= ;;
    '--- a/'*) file=${line#--- a/} ;;
    ' '* | '-'*) [ -z "$file" ] || old+=${line:1}$'\n' ;;
  esac
done < <(sed -n '/^diff --git /,$p' .init/rust.patch)
one_place
git apply --index --whitespace=nowarn .init/rust.patch
./.init/diff.sh | places >"$work/now"
places <.init/rust.patch >"$work/expected"
diff "$work/expected" "$work/now" || fail "a part of rust.patch is in another job, step or section than before"

echo "== rust, the default"
fresh_copy
./init.sh my.tool "$strange"
[ ! -e init.sh ] && [ ! -e .init ] && [ ! -e .github/workflows/template.yml ] || fail "a file of the template is left"
[ ! -e VERSION ] || fail "the repo has two versions"
if grep -rnw --exclude-dir=.git VERSION .; then fail "a file still names VERSION"; fi
grep -qxF "$strange" README.md || fail "README.md has another description"
commit_all
readme_guard
./check.sh
found=$(cargo metadata --no-deps --locked --format-version 1 | jq -r '.packages[] | .name, .version, .description')
[ "$found" = $'my-tool\n0.0.0\n'"$strange" ] || fail "Cargo.toml has other values: $found"
[ -z "$(git status --porcelain)" ] || fail "the checks changed a file"
version_check Cargo.toml $'[package]\nversion = "X"'

echo "== rust, after an update of every action"
fresh_copy
new=$(printf '%040d' 7)
for workflow in .github/workflows/*.yml; do
  sed -E "s/@[0-9a-f]{40} # .*/@$new # v99.0.0/" "$workflow" >"$work/new"
  cat "$work/new" >"$workflow"
done
commit_all
./init.sh name text
[ "$(grep -hoE '@[0-9a-f]{40} # .*' .github/workflows/*.yml | sort -u)" = "@$new # v99.0.0" ] || fail "an old pin is left"
grep -qF "uses: taiki-e/install-action@$new # v99.0.0" .github/workflows/ci.yml || fail "ci.yml does not install cargo-deny"

echo "== none"
fresh_copy
./init.sh my.tool "$strange" --lang none
[ ! -e init.sh ] && [ ! -e .init ] && [ ! -e .github/workflows/template.yml ] || fail "a file of the template is left"
[ "$(cat VERSION)" = 0.0.0 ] || fail "VERSION is missing"
grep -qxF "$strange" README.md || fail "README.md has another description"
if grep -rniE --exclude-dir=.git '\brust|cargo|clippy|crate' .; then fail "a trace of Rust is left"; fi
commit_all
readme_guard
./check.sh
version_check VERSION X

echo "== input that init.sh refuses"
fresh_copy
refuses
refuses name
refuses name text --lang
refuses name text --language rust
refuses name text --lang go
refuses 'a b' text
refuses .. text
refuses a/b text
refuses name ' '
refuses name $'one\ntwo'
refuses name $'one\ttwo'
refuses name 'a {{REPO}} b'
refuses name text dev@example.test
refuses 3d-tool text
refuses build text
echo '{{NAME}}' >notes.txt
if ./init.sh name text 2>"$work/log"; then fail "init.sh accepts a file with an unknown placeholder"; fi
grep -qF './notes.txt:1:{{NAME}}' "$work/log" || fail "init.sh does not name the file with the unknown placeholder"
[ "$(git status --porcelain)" = '?? notes.txt' ] || fail "init.sh changed a file before it refused"
rm notes.txt
cp .github/workflows/template.yml "$work/template.yml"
pin=$(grep 'uses: taiki-e/install-action@' "$work/template.yml")
for broken in "$pin"$'\n'"$pin" "# $pin" "${pin%% #*}" "${pin/@*/@v2}"; do
  new=$broken awk '/uses: taiki-e/ { print ENVIRON["new"]; next } { print }' "$work/template.yml" >.github/workflows/template.yml
  if ./init.sh name text 2>"$work/log"; then fail "init.sh accepts this pin: $broken"; fi
  grep -q 'must have exactly one line' "$work/log" || fail "init.sh does not explain the wrong pin"
  [ -e VERSION ] && [ -e .init ] || fail "init.sh changed a file before it refused"
done
rm .github/workflows/template.yml
if ./init.sh name text 2>"$work/log"; then fail "init.sh accepts a missing template.yml"; fi
grep -q 'template.yml is missing' "$work/log" || fail "init.sh does not say that template.yml is missing"
[ -e VERSION ] && [ -e .init ] || fail "init.sh changed a file before it refused"
cp "$work/template.yml" .github/workflows/template.yml
echo mine >Cargo.toml
if ./init.sh name text 2>"$work/log"; then fail "init.sh overwrites a Cargo.toml"; fi
[ "$(cat Cargo.toml)" = mine ] && [ -e VERSION ] || fail "init.sh changed a file before it refused"

for lang in rust none; do
  echo "== $lang, a failure half-way"
  fresh_copy
  chmod a-w LICENSE
  if ./init.sh name text --lang $lang 2>"$work/log"; then fail "init.sh ignores a file that it cannot write"; fi
  chmod u+w LICENSE
  grep -q 'To start again' "$work/log" || fail "init.sh does not say how to start again"
  grep -qF "Run: cd $(printf %q "$PWD")" "$work/log" || fail "init.sh does not name the folder"
  # The commands of the message.
  git restore .
  [ $lang = none ] || rm -f Cargo.toml Cargo.lock deny.toml rust-toolchain.toml src/main.rs
  [ -z "$(git status --porcelain)" ] || fail "the steps of the message leave changes"
  ./init.sh name text --lang $lang

  echo "== $lang, a failure half-way without a Git repo"
  fresh_copy
  rm -rf .git
  chmod a-w LICENSE
  if ./init.sh name text --lang $lang 2>"$work/log"; then fail "init.sh ignores a file that it cannot write"; fi
  grep -q 'a new copy of the template' "$work/log" || fail "init.sh does not say how to start again without Git"
  if grep -q 'git restore' "$work/log"; then fail "init.sh names a command that cannot work"; fi
done

echo "== none, without template.yml"
fresh_copy
rm .github/workflows/template.yml
./init.sh name text --lang none

echo "All tests passed."
