# agent-harness

Reproducibility package for a published article (JSS 2026, DOI 10.1016/j.jss.2026.113157). Correctness of the record matters more than tidiness. `ARTIFACTS.md` says which file backs which published figure.

## Standing rules
- Never change published artifacts: `results.json`, `results-mobile.json`, `chaos/*.json`, `audit/`, `eval/`, `visual-corpus/images/`, `paper.md`, `paper.pdf`. If one looks wrong, report it. Corrections go in `ERRATA.md`, and only the author decides them.
- `npm run harness:*` overwrites `results.json`. Run it in a throwaway copy.
- Never move or delete a tag or release. They are cited and archived on Zenodo.
- Do not strengthen a claim in the docs. Every number in them must trace to a committed file.
- No employer code, data or names beyond the existing disclosure.
- Live model runs cost money and are not reproducible. Do not start one without being asked.
- Changes go through a pull request that the author merges.

## Before calling anything done
Use the `verify` skill (`bash scripts/verify.sh`) and paste its output in the pull request.
