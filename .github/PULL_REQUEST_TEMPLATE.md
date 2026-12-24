## What and why

Briefly: what does this change, and what job does it serve? Link any related issue (`Closes #N`).

## Checklist

- [ ] One focused change; smallest clean diff.
- [ ] If it touches `CLAUDE-contract.md`: bumped `VERSION` and added a `CHANGELOG.md` entry.
- [ ] If it touches a charter doc/template: respects the meta-charter (no heuristics, no HOW, testable, write then cut).
- [ ] `bash test/run.sh` ends with `0 failed`.
- [ ] `bin/` stays POSIX-portable (macOS + Linux).
- [ ] No internal/private content; docs stay generic.
