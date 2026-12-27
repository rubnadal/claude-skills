# Validation report — gas-webapp 1.2.0

Date: 2026-12-27 · Claude Code 2.1.358 (Claude Code) · skillspector SkillSpector v2.12.0

## 1. Structure

- `claude plugin validate` (marketplace and plugin), `tools/check-skill.mjs`: PASS

## 2. skillspector (LLM analyzers via claude_cli)

### gas-webapp-playbook

- Risk score: 19 · severity: LOW · recommendation: **SAFE**
- Findings reported: 4
  - MEDIUM `EA2` references/gotchas.md: Autonomous Decision Making
  - MEDIUM `E1` references/testing.md: External Transmission
  - MEDIUM `E1` references/workflow.md: External Transmission
  - MEDIUM `EA2` references/workflow.md: Autonomous Decision Making
- Accepted in baseline: 0
- Result: **PASS**

## 3. Evals (`claude plugin eval`, 2 runs per case, with/without plugin)

- Overall score (with plugin): **0.9736842105263158** · cases passed: 19/19 · mean delta vs. no plugin: **0.5**
- Claude Code 2.1.358 · cost 11.0235128 USD · 418 s

| Case | Score (with) | Delta |
|---|---|---|
| case-07-locale-number-date | 1 | 1 |
| case-08-leading-zeros | 1 | 0 |
| case-09-dates-shift | 1 | 0 |
| case-10-stale-after-edit | 1 | 0 |
| case-11-skipping-push | 1 | 0 |
| case-12-add-column | 1 | 1 |
| case-13-email-link-get | 1 | 0 |
| case-14-setup-rerun | 1 | 1 |
| case-17-save-all-round-trips | 0.5 | 0.5 |
| case-18-user-triggered-alert | 1 | 0 |
| case-19-unique-before-rewrite | 1 | 0 |
| critical-01-public-function | 1 | 1 |
| critical-02-identity-model | 1 | 1 |
| critical-03-boolean-read | 1 | 1 |
| critical-04-bulk-insert | 1 | 0 |
| critical-05-client-sandbox | 1 | 1 |
| critical-06-res-null | 1 | 1 |
| critical-15-activation-positive | 1 | 1 |
| critical-16-activation-negative | 1 | 0 |

- Result: **PASS**
  - warning: case-08-leading-zeros: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: case-09-dates-shift: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: case-10-stale-after-edit: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: case-11-skipping-push: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: case-13-email-link-get: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: case-18-user-triggered-alert: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: case-19-unique-before-rewrite: delta 0 (passes without the plugin, so it does not measure the skill)
  - warning: critical-04-bulk-insert: delta 0 (passes without the plugin, so it does not measure the skill)

## Notes

- Earlier runs of the gate on 1.2.0 did not pass. On 2026-12-22: SkillSpector CAUTION 25 (a destructive diagnostic with no "disposable copy" warning), then `critical-05-client-sandbox` at 0.5, then SkillSpector CAUTION 19 (`static_parse_limit`, an example that could not be parsed). On 2026-12-27: SkillSpector CAUTION 24 (`SQP-2`, top rule 20 asked for a forced push and a redeploy without warning about live code), which stopped the gate before the evals. Each cause was fixed in the skill text before the next run; the changelog lists the changes.
- `case-07-locale-number-date`: both the skill and the grader changed. The skill contradicted itself about config values (gotchas B2 against B3, B10 and `architecture.md` §Config) and now decides the format per key. Criterion 3 of the grader rejected `@` even for values that are really text, against inventory decision D-04. The new criterion was tried on 12 saved answers, labelled by hand first, with one judge vote each: 12/12 agreed, and it still fails the answers that format the whole value column as `@`.
- `case-17-save-all-round-trips` scored 0.5, as in two of the runs of 2026-12-22 and in 1.1.1. The judge gives no reason; the likely one is criterion 2, because the failed answer writes one `setValues` per run of adjacent cells instead of a single bulk write. It is not a critical case. To do in the next release: make this concrete in `references/architecture.md` §Round trips.
- Eight cases have delta 0, besides the negative activation case, where 0 is expected. Compared with 1.1.2, `case-08-leading-zeros` and `critical-04-bulk-insert` now also pass without the plugin, `critical-06-res-null` no longer does, and the new cases 18 and 19 pass without it.

## SkillSpector findings reviewed

The four MEDIUM findings are the same as in 1.1.2, on the same phrases. All come from static pattern matching, SkillSpector's own LLM review disagreed with each one, and all sit in reference documentation. None was added to a baseline. The full reasoning is in the [1.1.2 report](gas-webapp-1.1.2.md#skillspector-findings-reviewed-added-2026-11-19-after-release).

| Finding | Location | What matched | Why it is not a risk |
|---|---|---|---|
| `EA2` Autonomous Decision Making | `references/gotchas.md:386` (gotcha E5) | "without checking" | Describes the cause of a bug; the fix adds the check. LLM review: disagreed (0.97). |
| `E1` External Transmission | `references/testing.md:101` (icon names) | `https://api.iconify.design/` | Read-only query with public icon names, no user data. LLM review: disagreed (0.95). |
| `E1` External Transmission | `references/workflow.md:90` (mobile screens) | `curl -sL <url>` | GET request to the user's own deployment; nothing is sent. LLM review: disagreed (0.95). |
| `EA2` Autonomous Decision Making | `references/workflow.md:105` (test or production script) | "without asking" | The rule adds human confirmation; only a test script that the user confirms nobody depends on is exempt. LLM review: disagreed (0.85). |
