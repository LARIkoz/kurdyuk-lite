#!/usr/bin/env bash
# Kurdyuk Lite — installer test suite (run by CI and by contributors).
# Exercises init/check across every --agent target, idempotency, drift
# detection, and the self-init guard. Exit code = number of failed checks.
#
# Usage: bash test/run.sh
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$SCRIPT_DIR/.." && pwd)"
KL="$REPO/bin/kurdyuk-lite"

PASS=0
FAIL=0
ok()  { printf '  ok:   %s\n' "$1"; PASS=$((PASS + 1)); }
bad() { printf '  FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }
mktmp() { mktemp -d 2>/dev/null || mktemp -d -t kltest; }

echo "Kurdyuk Lite installer test"
echo "  source: $REPO"
echo ""

[ -x "$KL" ] || chmod +x "$KL" 2>/dev/null || true

# 1. --agent matrix writes the right instruction file and verifies clean.
for pair in "claude:CLAUDE.md" "codex:AGENTS.md" "gemini:GEMINI.md"; do
  agent="${pair%%:*}"
  want="${pair##*:}"
  t="$(mktmp)"
  if "$KL" init "$t" --agent "$agent" >/dev/null 2>&1; then
    [ -f "$t/$want" ] && ok "init --agent $agent -> $want" || bad "init --agent $agent: $want missing"
    "$KL" check "$t" 2>&1 | grep -q "UP TO DATE" && ok "check $agent -> UP TO DATE" || bad "check $agent: not UP TO DATE"
  else
    bad "init --agent $agent exited non-zero"
  fi
  rm -rf "$t"
done

# 2. --agent all writes all three files.
t="$(mktmp)"
"$KL" init "$t" --agent all >/dev/null 2>&1
for f in CLAUDE.md AGENTS.md GEMINI.md; do
  [ -f "$t/$f" ] && ok "all -> $f" || bad "all -> $f missing"
done
rm "$t/AGENTS.md"
if "$KL" check "$t" >/dev/null 2>&1; then bad "missing --agent all target passed"; else ok "missing agent target fails check"; fi
rm -rf "$t"

# 3. Idempotency: re-running init keeps exactly one marker pair.
t="$(mktmp)"
"$KL" init "$t" >/dev/null 2>&1
"$KL" init "$t" >/dev/null 2>&1
n="$(grep -c 'KURDYUK-LITE-START' "$t/CLAUDE.md" 2>/dev/null || echo 0)"
[ "$n" = "1" ] && ok "idempotent re-init (one marker pair)" || bad "re-init left $n marker pair(s)"
rm -rf "$t"

# 4. Drift detection: a second marker pair makes check report BROKEN.
t="$(mktmp)"
"$KL" init "$t" >/dev/null 2>&1
printf '\n<!-- KURDYUK-LITE-START 9.9.9 -->\nx\n<!-- KURDYUK-LITE-END -->\n' >> "$t/CLAUDE.md"
"$KL" check "$t" 2>&1 | grep -q "BROKEN" && ok "drift -> BROKEN detected" || bad "drift not detected"
rm -rf "$t"

# 5. Self-init guard: refuse to init the framework repo onto itself.
if "$KL" init "$REPO" >/dev/null 2>&1; then
  bad "self-init guard did NOT trigger (framework repo would be corrupted)"
else
  ok "self-init guard refuses the framework repo"
fi

# 6. Fresh installations expose named reviews to Git, not session notes.
t="$(mktmp)"
git -C "$t" init -q
"$KL" init "$t" >/dev/null
d="$t/.kurdyuk-lite/runs/example"
mkdir -p "$d"
cp "$t"/.kurdyuk-lite/templates/*.md "$d/"
if "$KL" check-run "$d" >/dev/null; then
  ok "fresh installed templates pass check-run"
else
  bad "fresh installed templates fail check-run"
fi
touch "$d/research.md" "$d/state.md" "$d/private.md"
if [ -s "$t/.kurdyuk-lite/templates/research.md" ] &&
   ! git -C "$t" check-ignore -q .kurdyuk-lite/runs/example/research.md &&
   git -C "$t" check-ignore -q .kurdyuk-lite/runs/example/state.md &&
   git -C "$t" check-ignore -q .kurdyuk-lite/runs/example/private.md; then
  ok "new project shares reviewed artifacts and keeps local working files private"
else
  bad "new project template or Git visibility"
fi

# 7. Upgrade keeps historical run contents private and installs the new template.
printf '.kurdyuk-lite/runs/\n' > "$t/.gitignore"
rm "$t/.kurdyuk-lite/templates/research.md"
"$KL" init "$t" >/dev/null
if git -C "$t" check-ignore -q .kurdyuk-lite/runs/example/research.md &&
   test -s "$t/.kurdyuk-lite/templates/research.md"; then
  ok "upgrade preserves ignored runs and restores research template"
else
  bad "upgrade visibility or missing template"
fi

# A malformed partial marker must be rejected before --agent all edits other files.
cp "$t/CLAUDE.md" "$t/claude-before"
printf '<!-- KURDYUK-LITE-END -->\n' > "$t/AGENTS.md"
if "$KL" init "$t" --agent all >/dev/null 2>&1 ||
   ! cmp -s "$t/CLAUDE.md" "$t/claude-before" || [ -e "$t/GEMINI.md" ]; then
  bad "partial marker corrupted a multi-agent update"
else
  ok "incomplete markers reject a multi-agent update before mutation"
fi
if "$KL" check "$t" >/dev/null 2>&1; then bad "broken check returned success"; else ok "broken check exits nonzero"; fi

# A detached checker without the contract cannot verify a target.
mkdir -p "$t/detached/bin"
cp "$KL" "$t/detached/bin/"
if "$t/detached/bin/kurdyuk-lite" check "$t" >/dev/null 2>&1; then
  bad "missing verifier source passed"
else
  ok "missing verifier source exits nonzero"
fi
if bash "$SCRIPT_DIR/install-edge.sh" "$t/bootstrap-case"; then ok "offline bootstrap and update"; else bad "bootstrap integration"; fi
rm -rf "$t"

# 8. User files keep their meaning: last .gitignore rule and agent-file symlinks.
t="$(mktmp)"
printf '.kurdyuk-lite/runs/\nnode_modules' > "$t/.gitignore"
printf 'User rule\n' > "$t/CLAUDE.md"
ln -s CLAUDE.md "$t/AGENTS.md"
"$KL" init "$t" --agent all >/dev/null
"$KL" init "$t" >/dev/null
if grep -qx 'node_modules' "$t/.gitignore"; then ok "unterminated .gitignore rule survives"; else bad "last .gitignore rule merged"; fi
if [ -L "$t/AGENTS.md" ] && [ "$(grep -c 'KURDYUK-LITE-START' "$t/CLAUDE.md")" = 1 ] &&
   grep -qx 'User rule' "$t/CLAUDE.md" && "$KL" check "$t" >/dev/null; then
  ok "symlinked agent file stays a link"
else
  bad "symlinked agent file replaced or damaged"
fi
printf 'text on the marker line\n' > "$t/tail"
{ sed '$d' "$t/CLAUDE.md"; printf '%s ' '<!-- KURDYUK-LITE-END -->'; cat "$t/tail"; } > "$t/GEMINI.md"
cp "$t/GEMINI.md" "$t/before"
if "$KL" init "$t" --agent gemini >/dev/null 2>&1 || ! cmp -s "$t/GEMINI.md" "$t/before"; then
  bad "text on a marker line lost"
else
  ok "text on a marker line stops init before mutation"
fi
rm -rf "$t"

if bash "$SCRIPT_DIR/run-check.sh"; then ok "run consistency regressions"; else bad "run consistency suite"; fi

echo ""
echo "RESULT: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] || exit "$FAIL"
