# Lessons inbox

The landing place for lessons learned in a source project that are not in a skill yet. A session working on a project (or its author) writes the lesson here. A later session in this repository turns it into a rule and a release. Nothing here is in a released skill until its entry says so.

## How to hand over a lesson (from any project)

1. Check that the lesson is new: search the skill (`plugins/<plugin>/skills/`) and `docs/sources/inventory.md` for the symptom and for the rule. If an existing rule covers only part of it, say which rule (`R-nn`) and what is missing.
2. Add an entry under **Pending**, using the template below. Write in English and generalise it: no local paths, script ids, real email addresses, or institution or person names. Commit hashes and repo-relative paths in the source project are fine as evidence.
3. Do not edit the skill, the inventory or the per-project file from the project session. Processing happens here (next section), so that every rule goes through the release gate.

Template:

```markdown
### <PROJECT>-<nn> — <the lesson in one line>
- **Plugin:** <plugin name>
- **Symptom:** what you see, in the words you would search for (exact error text if any).
- **Cause:** why it happens.
- **Rule:** what to do instead, stated so that it can be checked in code review or by a test.
- **Covered by:** `R-nn` (partly: what it misses), or "nothing".
- **Origin:** project, date, how sure (seen once, reproduced, measured).
- **Evidence:** commits, tests or files in the source project.
- **Suggested destination:** reference file and section, gotcha id, eval case if one would discriminate.
```

Number entries after the last one in `docs/sources/<project>.md`, so the id does not change when the entry moves.

## How to process an entry (in this repository)

1. Move the entry to `docs/sources/<project>.md`, in its area, with the fields used there (`Area`, `Evidence`, `In v0.2.1: no`).
2. Add or extend the rule in `docs/sources/inventory.md` (`R-nn`, `Confirmed n/3`, `Destination`).
3. Change the skill text, add the `CHANGELOG.md` entry and an eval case when the lesson changes an agent's answer, bump the version and run the gate (`docs/CONTRIBUTING.md` §Validating and releasing).
4. Under **Done** below, leave one line: entry id → rule id → version.

## Pending

(empty)

## Done

- ATECA-55 → R-173 → gas-webapp 1.2.0
