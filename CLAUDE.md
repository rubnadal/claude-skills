# claude-skills — instructions for Claude Code

This repo is a Claude Code plugin marketplace that publishes validated skills to the community. `docs/CONTRIBUTING.md` is the source of truth for what a lesson looks like, where content goes, skill limits, eval cases and the release gate: read it before changing a skill. This file adds only what an agent working here needs on top of it.

## Map

- `.claude-plugin/marketplace.json`: the marketplace; one entry per plugin.
- `plugins/<plugin>/`: `plugin.json` (version), `README.md`, `CHANGELOG.md`, `evals/`, `skills/<skill>/` (`SKILL.md`, `references/`, `templates/`).
- `docs/sources/`: where every rule comes from (per-project notes and `inventory.md` with rule ids `R-nn` and decisions `D-nn`). `lessons-inbox.md` holds lessons handed over from projects and not processed yet: check its **Pending** section when starting a release. `docs/design/`: design decisions. `docs/validation/`: one report per released version, written by the gate.
- `tools/`: the release gate (`validate.sh`), its checkers and their tests.
- Not versioned: `docs/plans/` (working plans) and `plugins/*/evals/results/` (eval traces, may hold local paths).

## Working rules

- **Every change to a skill is a release.** Work on a branch, bump `version` in `plugin.json` (semver as in `docs/CONTRIBUTING.md`), add a `CHANGELOG.md` entry, run the full gate, commit, fast-forward `main`, then `claude plugin tag plugins/<plugin>`. Never edit a released tag.
- **Never push without explicit confirmation from the maintainer**, not even after a passing gate. Pushing `main` and pushing the tag are separate commands; both need the go-ahead.
- **Commit messages in Catalan** (repo convention), ending with the co-author line when an agent wrote the change.
- **Public repo: no private data.** No local paths, real email addresses, script ids, or institution and person names besides the author credit. The gate checks the patterns it can; review the rest yourself, including eval prompts and validation reports.
- **Do not touch the source projects.** Lessons are copied here and generalised; the projects keep their own local skills and `CLAUDE.md`.
- **Evidence over memory.** A new rule needs an origin (`docs/sources/`). A point that is not proven keeps a hedge in its wording. To remove a hedge, verify it first (for Apps Script, a throwaway script in a new spreadsheet), then record the result in the inventory decision (`D-nn`) and in the changelog.
- **Keep the three places in step.** A rule change touches the skill text, its inventory entry or decision, and, if behaviour changes, the eval case that covers it.

## The gate

```bash
bash tools/validate.sh <plugin> --structure-only   # ~15 s, free; includes the static skillspector scan
bash tools/validate.sh <plugin>                    # ~10 USD, 4 evals at a time (EVAL_JOBS): skillspector + evals with and without the plugin
node --test tools/test/*.test.mjs                  # pass the glob; a bare folder fails on recent Node
```

Ask the maintainer before running the full gate (it costs money). Run it in the background and wait for it to finish: the eval log stays almost empty until the end, which is not a hang.

## Pitfalls already met

- YAML frontmatter: a `description` containing `: ` is invalid; use ` — ` instead.
- Judge model: keep `sonnet` (`EVAL_JUDGE`); a smaller judge was too noisy.
- LLM graders judge behaviour, not wording: never require a specific function name, and never a criterion the prompt gives no basis for.
- One failed run out of two on a non-critical case is usually judge or model noise. Read the evidence in the eval JSON before changing a skill or a grader; change a grader only if the failure repeats across releases.
- A case with delta 0 passes without the plugin and does not measure the skill (see `docs/CONTRIBUTING.md`).
- A skill installed locally in a project with the same purpose wins over the plugin inside that project; test activation from a neutral folder.
- After **every** edit to a skill, however small, run `--structure-only` again before paying for anything. In 1.2.0 a one-line example with nested backticks made `SKILL.md` unparseable (`static_parse_limit`, CAUTION with the same score and findings) and wasted a full gate.
- skillspector's LLM findings change between runs and also land on old text. Read each one: in 1.2.0 the three new ones were right (a token written to the log, a destructive diagnostic with no "disposable copy" warning, a QR sent to a third party). The four usual MEDIUM findings already use 19 points and one more MEDIUM gives CAUTION, so scan with the LLM on its own until it is SAFE before running the full gate.
- When an eval case fails, test the fix with that case alone (`claude plugin eval plugins/<plugin> --case <name> --runs 6 --ablation none --judge-model sonnet`, ~1 USD) before another full gate. If a case keeps failing, look for two rules in the skill that contradict each other before blaming the model or the grader (case-07: gotchas B2 against B3).
- Read the gate's own verdict (`VALIDATION PASSED`/`FAILED`), not the exit code of a wrapper command.
- skillspector 2.14.0 stops reading a JavaScript file at `someRegex.exec(…)` (`AE1`, cause `command_string_runtime`; it seems to take it for running a command): use `matchAll` or `match` in templates. The exact line is in `parser_diagnostic` of the JSON report.
- skillspector `AE1 static_parse_limit`: fix the content (simplify the construct it cannot parse) rather than adding it to the baseline. Any baseline entry needs a written `reason`.
