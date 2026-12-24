#!/usr/bin/env bash
# Offline bootstrap integration test. Git permits only the local file transport.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:?pass a temporary test directory}"
repo="$work/source"
remote="$work/upstream.git"
target="$work/project with spaces"
install="$work/installed"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL="$work/gitconfig" GIT_ALLOW_PROTOCOL=file
export GIT_AUTHOR_NAME=Fixture GIT_AUTHOR_EMAIL=fixture@example.invalid
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
mkdir -p "$repo/.kurdyuk-lite" "$target"
cp -R "$root/bin" "$root/templates" "$repo/"
cp "$root/VERSION" "$root/CLAUDE-contract.md" "$repo/"
cp "$root/.kurdyuk-lite/README.md" "$root/.kurdyuk-lite/STARTER-PROMPT.md" "$repo/.kurdyuk-lite/"
git -C "$repo" init -q
git -C "$repo" add .
git -C "$repo" commit -qm fixture
git clone --bare -q "$repo" "$remote"
git config --file "$GIT_CONFIG_GLOBAL" url."file://$remote".insteadOf https://github.com/LARIkoz/kurdyuk-lite.git
# Relocate the fixed user install directory while exercising the real bootstrap steps.
sed 's|^INSTALL_DIR=.*$|INSTALL_DIR="$TEST_INSTALL_DIR"|' "$root/bin/kurdyuk-install" > "$work/bootstrap"
export TEST_INSTALL_DIR="$install"
run_install() { bash "$work/bootstrap" "$target" "$@" > "$work/output"; }

printf 'User-owned prefix\n' > "$target/AGENTS.md"
run_install --agent codex
test -d "$install/.git"
grep -q '^HEALTH: UP TO DATE' "$work/output"
printf 'User-owned suffix\n' >> "$target/AGENTS.md"
printf '\nFixture release note\n' >> "$repo/CLAUDE-contract.md"
git -C "$repo" commit -qam update
git --git-dir="$remote" fetch -q "$repo" "HEAD:$(git --git-dir="$remote" symbolic-ref HEAD)"
run_install
grep -qx 'Fixture release note' "$target/AGENTS.md"
grep -qx 'User-owned prefix' "$target/AGENTS.md"
grep -qx 'User-owned suffix' "$target/AGENTS.md"
test ! -e "$target/CLAUDE.md"

run_install --agent all
run_install
mv "$target/GEMINI.md" "$work/missing-gemini"
if "$install/bin/kurdyuk-lite" check "$target" >/dev/null; then
  echo "Missing previously installed agent passed" >&2; exit 1
fi
run_install
test -s "$target/GEMINI.md"
mv "$target/.kurdyuk-lite/templates/research.md" "$work/missing-template"
if "$install/bin/kurdyuk-lite" check "$target" >/dev/null; then
  echo "Missing research template passed" >&2; exit 1
fi
run_install
test -s "$target/.kurdyuk-lite/templates/research.md"

mv "$remote" "$work/offline.git"
cp "$target/AGENTS.md" "$work/before"
if run_install 2>"$work/stderr"; then
  echo "Offline bootstrap falsely succeeded" >&2; exit 1
fi
cmp "$work/before" "$target/AGENTS.md"
grep -q 'Could not update' "$work/stderr"
echo "Offline bootstrap clone, update, reinit, missing-artifact and failure checks passed."
