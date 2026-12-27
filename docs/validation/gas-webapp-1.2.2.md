# Validation report — gas-webapp 1.2.2

Date: 2026-12-27 · Claude Code 2.1.358 (Claude Code) · skillspector SkillSpector v2.14.0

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

- Overall score (with plugin): **1** · cases passed: 19/19 · mean delta vs. no plugin: **0.5263157894736842**
- Claude Code 2.1.358 · cost 11.366668599999995 USD · 439 s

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
| case-17-save-all-round-trips | 1 | 1 |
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

- The advice of the skill has not changed since 1.2.1. The only skill file touched is `templates/public-surface.test.js`: its two `RegExp.exec()` calls are now `matchAll` and `match`, with the same test output.
- First release scanned with SkillSpector 2.14.0. It closes the pending item of the [1.2.1 report](gas-webapp-1.2.1.md#notes): 2.14.0 now reads the 12 files completely (coverage 100%), and the two HIGH `AE1` findings are gone.
- This is the first full run of the gate on 1.2.2.
- Eight cases have delta 0, besides the negative activation case, where 0 is expected. Compared with 1.2.1, `case-18-user-triggered-alert` goes from 0.5 to 0 (it passed every run without the plugin, as in 1.2.0) and `critical-02-identity-model` from 0.5 to 1. The mean delta is the same. Both changes are in the runs without the plugin, not in the skill.

## SkillSpector findings reviewed

The four MEDIUM findings are the same as in 1.1.2, 1.2.0 and 1.2.1, on the same phrases, now reported by 2.14.0. All come from static pattern matching, SkillSpector's own LLM review disagreed with each one, and all sit in reference documentation. None was added to a baseline. The full reasoning is in the [1.1.2 report](gas-webapp-1.1.2.md#skillspector-findings-reviewed-added-2026-11-19-after-release).

| Finding | Location | What matched | Why it is not a risk |
|---|---|---|---|
| `EA2` Autonomous Decision Making | `references/gotchas.md:386` (gotcha E5) | "without checking" | Describes the cause of a bug; the fix adds the check. LLM review: disagreed (0.97). |
| `E1` External Transmission | `references/testing.md:101` (icon names) | `https://api.iconify.design/` | Read-only query with public icon names, no user data. LLM review: disagreed (0.95). |
| `E1` External Transmission | `references/workflow.md:90` (mobile screens) | `curl -sL <url>` | GET request to the user's own deployment; nothing is sent. LLM review: disagreed (0.95). |
| `EA2` Autonomous Decision Making | `references/workflow.md:105` (test or production script) | "without asking" | The rule adds human confirmation; only a test script that the user confirms nobody depends on is exempt. LLM review: disagreed (0.85). |
