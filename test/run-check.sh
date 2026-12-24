#!/usr/bin/env bash
# Exercise resume and progress consistency with a minimal synthetic run.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
checker="$root/bin/kurdyuk-run-check"
fixture=$(mktemp -d)
cd "$fixture"
# Remove only the files this fixture creates.
trap 'rm -f state.md gate-log.md plan.md todo.md result result-log.txt; cd /; rmdir "$fixture"' EXIT
assert_status() {
  local expected=$1 actual=0
  "$checker" . >result 2>&1 || actual=$?
  if [[ "$actual" != "$expected" ]]; then
    echo "FAIL $2: expected $expected, got $actual (fixture: $fixture)" >&2
    cat result >&2
    exit 1
  fi
}
state() {
  printf '%s\n' "- **Phase:** $1 — current" "- **Latest gate:** $2" > state.md
}
printf '%s\n' '# Legacy state' > state.md
assert_status 2 legacy
state 1 none
printf '%s\n' '<!--' '## G1 | Phase 1 | OK' '-->' > gate-log.md
printf '%s\n' '## Tasks' '### Task 1: Preserve user input' > plan.md
printf '%s\n' '## Tasks' '- [ ] Task 1: Preserve user input' > todo.md
assert_status 0 fresh
# Pasted Markdown examples are evidence, never decisions.
state 2 G1
printf '%s\n' '  ```md' '## G1 | Phase 1 | OK' '  ```' > gate-log.md
assert_status 1 indented-fenced-example
printf '%s\n' '````md' '```' '## G1 | Phase 1 | OK' '````' > gate-log.md
assert_status 1 inner-short-fence
printf '%s\n' '    ## G1 | Phase 1 | OK' > gate-log.md
assert_status 1 indented-code-example
state 1 none
printf '%s\n' '| Date | Gate | Decision |' '| --- | --- | --- |' '| 2026-07-26 | Adoption | Approved |' > gate-log.md
assert_status 1 partial-legacy-migration
printf '%s\n' '# Gate log' > gate-log.md
printf '%s\n' '## Tasks' '- [x] Task 1: Preserve user input [proof](https://example.test/check)' > todo.md
assert_status 1 premature-implementation
printf '%s\n' '## Tasks' '- [ ] Task 1: Preserve user input' > todo.md
printf '%s\n' '## G1 | Phase 1 | REVISE' >> gate-log.md
assert_status 1 stale
state 1 G1
assert_status 0 revised
printf '%s\n' '## G3 | Phase 1 | OK' >> gate-log.md
state 2 G3
assert_status 1 skipped-gate-id
printf '%s\n' '## G1 | Phase 1 | REVISE' '## G2 | Phase 2 | OK' > gate-log.md
state 2 G2
assert_status 1 skipped-phase
printf '%s\n' '## G1 | Phase 1 | REVISE' > gate-log.md
for phase in 1 2 3 4; do
  printf '## G%d | Phase %d | OK\n' "$((phase+1))" "$phase" >> gate-log.md
done
state 5 G5
assert_status 0 approved-plan
printf '%s\n' '## Tasks' '- [ ] Task 1: Replace user input' > todo.md
assert_status 1 mismatched-title
printf '%s\n' '## Tasks' '- [x] Task 1: Preserve user input' > todo.md
assert_status 1 missing-proof
printf '%s\n' '## Tasks' '- [x] Task 1: Preserve user input [proof](result-log.txt)' > todo.md
assert_status 1 broken-proof
echo 'Expected assertion passed' > result-log.txt
assert_status 0 valid-proof
printf '%s\n' '- [ ] Task 2: Widen scope' >> todo.md
assert_status 1 unplanned-task
printf '%s\n' '## Tasks' '- [ ] Task 1: Preserve user input' > todo.md
printf '%s\n' '## G6 | Phase 5 | OK' >> gate-log.md
state 6 G6
assert_status 1 incomplete-implementation
printf '%s\n' '## Tasks' '- [x] Task 1: Preserve user input [proof](https://example.test/ci/123)' > todo.md
printf '%s\n' '## G7 | Phase 6 | OK' '## G8 | Phase 6 | NOTE' >> gate-log.md
state 6 G8
assert_status 0 superseding-note
printf '%s\n' '## G9 | Phase 6 | OK' >> gate-log.md
state 6 G9
assert_status 1 repeated-approval
echo 'Run consistency checks passed.'
