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

4. **The RESEARCHER on real models,** before it counts as ready; no part
   has run on one. First what the stand-in CLIs could not show: that
   `claude --restricted` writes a part's file and searches the web under
   `-p`, and whether `agy` has a tool to search inside its jail. Then
   planted defects: a request with a presupposition, a word that pushes
   and an option ruled out, all three to be listed by the audit; no read
   of `skeptic.md` in the proponent's log; a `proponent.md` with one
   bridge in words alone, to be discarded by the synthesis with the field
   it lacks named. Then one real question run twice, with the hypothesis
   and with its negation as the one to attack: the two reports must agree
   on what holds, and a one-context run of the bare question is the
   baseline. The question proposed is item 7's, since a measurement can
   score its report afterwards. The record goes to `measurements/`.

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
