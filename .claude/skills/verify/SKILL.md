---
name: verify
description: Prove a change to agent-harness works before calling it done. Use after any edit, dependency update or before opening or approving a pull request.
---
# Verify agent-harness

Goal: evidence that the code still runs and the published numbers still hold.

1. Run `bash scripts/verify.sh`. It works on a temporary copy, offline, in under a minute. It needs Node 20+, Python 3 and `origin/main` fetched.
2. If the change touches something the script does not run, exercise that too, or say it was not exercised:
   - `harness.ts` or `providers/stub.ts`: run `npm run harness:stub` in a throwaway copy, because it overwrites `results.json`.
   - `visual-corpus/render.ts`, `chaos/score-healing.mjs`, `chaos/healenium-duel.py`, and the live providers need a browser, Docker, a target app or a model. Never claim these were tested unless they were.
3. Report the PASS/FAIL lines as printed. Work is done only when the last line is `VERIFIED`.

Hard rules
- A failure is a finding. Do not edit an expected value, a test or a result file to get a pass.
- `FROZEN_OK=1` is only for a data change the author approved. Say so in the pull request.
