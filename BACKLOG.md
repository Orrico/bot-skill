# Backlog

What is left, by priority. A finished item leaves this file for the
CHANGELOG.

## Measure

1. **The sharpened checks' effect on send-backs.** The share of `tests`
   and of the TASK's causes among the classified causes of rounds closed
   after 2026-12-07, against 12 and 28 of 38. Wait for about 40 classified
   causes (`measurements/2026-12-07-harvest-proposals.md`).
2. **A real delegated review** reading `REVIEWER.md` alone, by
   `measurements/tools/delegate-usage.sh`, against 254k → 181k on the
   throwaway TASK (`measurements/2026-11-19-roles-review.md`).
3. **The lean delegate on what it has not run:** a mutation through
   `mutate.sh`, and the `agy` path, once each.

4. **The RESEARCHER's two untested claims,** before it counts as ready.
   One run on real models showed the mechanism and changed the role
   (`measurements/2026-12-07-researcher-first-run.md`); what it did not
   test: planted defects — a request with a presupposition, a word that
   pushes and an option ruled out, all three to be listed by the audit,
   and a `proponent.md` with one bridge in words alone, to be discarded
   by the synthesis with the field it lacks named; and one real question
   run twice, with the hypothesis and with its negation as the one to
   attack: the two reports must agree on what holds, and a one-context
   run of the bare question is the baseline. The first run's question was
   item 7's, with the hypothesis alone. Each synthesis row of the
   telemetry now says which side was read first, to compare with the side
   whose reading the report takes.

## Decide

5. **A goal gate for AUTO in Claude Code.** `/goal` with the campaign's
   completion conditions, and an exit when all that is left is blocked, so
   that a separate evaluator, not the model, decides the run may stop.
   Waits on a design decision; `agy` has no equivalent.
6. **A spend cap per TASK.** `--max-budget-usd` caps a `claude -p` run;
   untested on a subscription. If it holds, `delegate.sh` could take one.
7. **Session resume on send-backs (`delegate.sh -g`).** Persist the session
   ID per TASK (and for `agy`, bind a per-TASK state directory under `/tmp`
   instead of `--tmpfs`, keeping host WAL isolation) and pass `--resume`
   (`claude`) or `--conversation` (`agy`) on `-g` when CLI and model match,
   falling back to a fresh session on escalation, CLI change or missing
   state.
