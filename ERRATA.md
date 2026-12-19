# Errata

These corrections concern the article that this repository accompanies:

> Malhotra, S. (2026). "LLM Self-Healing of Web Locators as Assisted Triage: An Adversarial Benchmark, Deployment Lessons, and an Unconfirmed Cross-Layer Observability Blueprint." *Journal of Systems and Software*, 113157. https://doi.org/10.1016/j.jss.2026.113157

The reviewers of a later workshop paper recomputed the per-case results in `chaos/` and found four statements in the article (and in `paper.md` and the SSRN pre-print) that do not match them. Each was re-checked against the files named below. A corrigendum is being prepared for the journal. The main finding is unchanged: the LLM healer's repairs often pass the test while selecting the wrong element (14 of 53 Supabase cases, about 26%).

## 1. Healenium on id targets

- **Stated:** on `#id` targets Healenium "succeeds on 12 of 23 cases (52%) with no false-heals".
- **Correct:** 12 recovered and **11 false heals** on the 23 id targets.
- **Check:** `chaos/res-sb-healenium.json`, rows whose `brittleSelector` in `chaos/perturb-supabase.json` starts with `#`.

## 2. LLM healer vs. Healenium

- **Stated:** the LLM healer's recovery is reported "above … Healenium (23%)".
- **Correct reading:** both figures use the same 53 Supabase cases (the cases common to the Playwright run, 56 scored, and the Healenium-in-Selenium run, 57 scored), but the tools did not act on the same cases. The LLM healer was called on all 53. Healenium acts only when the broken selector raises an error, which happened on the 23 id targets; on the 30 utility-class targets the broken selector matched a neighbouring element and Healenium was never invoked. 16 of the LLM healer's 33 recoveries come from those 30 cases.
- **On the 23 cases where both tools ran:** LLM healer 17 recovered, 6 false heals; Healenium 12 recovered, 11 false heals.
- **Check:** `chaos/res-sb-allresolvers.json` (`byResolver.cascade`) and `chaos/res-sb-healenium.json`.

## 3. A/B design

- **Stated:** "Variant B receives additional structural context as well as a different delivery path."
- **Correct:** both variants use the same call path; Variant B differs only by the added cross-layer context in the prompt. The A/B result (N = 57, discordant pairs 8 vs 3, exact McNemar p ≈ 0.23) is unchanged.
- **Check:** `chaos/coupling-ab.mjs`.

## 4. Confidence thresholds

- **Stated:** the cascade's accept thresholds (DOM ≥ 0.7, vision ≥ 0.6) and their provenance are discussed as bearing on the benchmark numbers.
- **Correct:** the thresholds belong to the production cascade (`intelligence.ts`). The script that produced the benchmark numbers, `chaos/score-healing.mjs`, asks the model for a candidate index and applies no confidence threshold.

*Added 19 December 2026.*
