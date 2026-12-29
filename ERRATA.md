# Errata

These corrections concern the article that this repository accompanies:

> Malhotra, S. (2027). "LLM self-healing of web locators as assisted triage: An adversarial benchmark, deployment lessons, and an unconfirmed cross-layer observability blueprint." *Journal of Systems and Software*, 245, 113157. https://doi.org/10.1016/j.jss.2026.113157

Several statements in the article do not match the per-case results in `chaos/`. `paper.md` and the SSRN copy contain some or all of the same statements. A corrigendum is being prepared for the journal. Section numbers follow the accepted manuscript. The per-case results have not changed.

**Effect on the conclusions.** The recommendation is unchanged: use LLM healing as assisted triage behind human review, not unattended in CI. Two claims change. Healenium did make false heals on `#id` targets (item 3), and the study does not establish that the LLM healer repairs better than Healenium on the cases where both acted (item 4).

## 1. The false-heal rate of about 26% describes one of four combinations

- **Stated (Abstract; also Sections 1, 7, 8 and 10):** the healer resolved the wrong element "in roughly a quarter of cases (~26% false-heals)", next to a recovery range that covers two applications and two model families.
- **Correct:** 26–45%, depending on the application and the model.

| Common cases | Hosted model | Open-weights model |
|---|---|---|
| Supabase Studio | 14/53 (26%) | 18/53 (34%) |
| Grafana | 25/80 (31%) | 36/80 (45%) |

- **Check:** `res-sb-allresolvers.json`, `res-gf-allresolvers.json` (`byResolver.cascade`), `res-sb-ollama.json`, `res-gf-ollama.json`.

## 2. Misses and false heals (Section 5.2)

- **Stated:** "When uncertain it more often returns a miss than silently resolves the wrong element."
- **Correct:** the opposite. On Supabase Studio the hosted healer had 14 false heals and 6 misses. False heals also outnumbered misses in the other three combinations.

## 3. Healenium on `#id` targets (Section 5.2)

- **Stated:** recovery "succeeds on 12 of 23 cases (52%) with no false-heals".
- **Correct:** 12 recovered and **11 false heals** on the 23 `#id` cases in the common set of 53 (Table 1). In Healenium's own run of 57 scored cases there are 27 `#id` cases: 12 recovered and 15 false heals.
- **Also:** the article says an intent-based healer "avoids" the failure seen on utility-class targets. On those 30 cases the hosted LLM healer recovered 16, selected the wrong element in 8 and missed 6.
- **Check:** `res-sb-healenium.json`, rows whose `brittleSelector` in `perturb-supabase.json` starts with `#`.

## 4. LLM healer and Healenium (Abstract, Highlights, Sections 1 and 5.2)

- **Stated:** the LLM healer's recovery is reported as above Healenium's 23%.
- **Correct reading:** both figures use the same 53 cases, but Healenium acts only when the broken selector raises an error, which happened on 23 of them. On those 23, the LLM healer recovered 17 with 6 false heals, and Healenium recovered 12 with 11 false heals. The recovery difference is not statistically significant (discordant pairs 8 and 3, exact McNemar p ≈ 0.23, computed post hoc). Healenium was run on Supabase Studio only.

## 5. A/B design (Sections 4.3 and 5.4)

- **Stated:** "Variant B receives additional structural context as well as a different delivery path."
- **Correct:** both variants use the same call. Variant B differs only by the added cross-layer context in its prompt. The result is unchanged (N = 57, discordant pairs 8 and 3, exact McNemar p ≈ 0.23).
- **Also:** Variant A is described as "exactly" the benchmark healer. Its prompt is worded slightly differently.
- **Check:** `coupling-ab.mjs`, `score-healing.mjs`.

## 6. Confidence thresholds (Sections 3.3 and 8)

- **Stated:** the origin of the accept thresholds (0.7 and 0.6) matters to how far the benchmark numbers generalize.
- **Correct:** the thresholds belong to the cascade in `intelligence.ts`. The benchmark and A/B scripts apply no confidence threshold.

## 7. Table labels

- **Table 1:** the "Median heal" column reports the mean time over recovered cases in each resolver's own run. For Healenium the mean is 315 ms and the median is 290.5 ms.
- **Table 2:** bands are counted on the 56 cases scored in the Playwright run (LLM healer 35/56), not on the 53 common cases of Table 1 (33/53).

*First added 19 December 2026 with four items. Revised 29 December 2026: items 1, 2 and 7 added, both Healenium denominators stated, the effect on the conclusions restated, and the sentence on how the errors were found removed.*
