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

### ATECA-55 — A save that rewrites the whole sheet must check unique fields on the server before clearing it
- **Plugin:** gas-webapp
- **Symptom:** An admin added a user whose email was already in the users table, pressed "save all", and the sheet ended up with two rows for the same email. No error, on the client or on the server.
- **Cause:** The batch save clears the data rows and writes the list sent by the client back in one go. Nothing checked that the email, the natural key, was unique in that list. The client only gave the new row a fresh id, so even a check on repeated ids would have let the duplicate through. Lookups by email then match whichever row comes first, so the duplicate also breaks role checks and the token map.
- **Rule:** When a save rewrites a whole table from a list sent by the client, the server rejects the list if any field that must be unique repeats (emails normalised with `toLowerCase().trim()`, R-13). It checks before touching the sheet and returns the offending values (`{ok: false, duplicates: [...]}`), so nothing is cleared. The client runs the same check before sending, to mark the rows in red and keep the save bar open, but the server check is the one that counts: the sheet can also be edited by hand and other clients can send stale lists. Cover the helper with a unit test (case variants, surrounding spaces, empty values ignored), plus a test that the writer returns before its first `clearContent`/`setValues`.
- **Covered by:** `R-159` (partly: it rejects a batch *key* repeated in the batch, i.e. the same record twice; it does not cover a unique *field* repeated across different records, nor say that a whole-sheet rewrite must validate before clearing). `R-13` (normalise emails) lists duplicate detection but not where it must run.
- **Origin:** ATECA, 2026-11-25, seen once in production, fix verified in production (adding an existing email now blocks the save).
- **Evidence:** commit `9a54006`; `tests/usuaris-duplicats.test.js`; server helper `_correusDuplicats_` in `AdminFunctions.gs` (called first in the batch save of users).
- **Suggested destination:** `references/architecture.md` §Round trips, next to "Save all = one batch call" (extend the `saveBatch_` sketch with a `uniqueOf` check over the whole list); a gotcha row in `references/gotchas.md` §B (Sheets as a database). An eval case could ask for a "save all users" function that clears and rewrites the sheet; the criterion is a server-side uniqueness check on email before the clear.

## Done

(empty)
