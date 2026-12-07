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
4. **The RESEARCHER on one question worded both ways,** before it counts
   as ready. One real question run twice, with the hypothesis and with
   its negation as the one to attack: the two reports must agree on what
   holds, and a one-context run of the bare question is the baseline. The
   first run's question was item 7's, with the hypothesis alone. Each
   synthesis row of the telemetry says which side was read first, to
   compare with the side whose reading the report takes.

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
8. **The audit on a request's "Constraints".** On the request with planted
   defects the audit listed the three lines of "Constraints" under
   "Neither a fact nor a decision", as what the requester wants
   (`measurements/2026-12-07-researcher-planted-defects.md`):
   `roles/researcher/audit.md` does not say that the section holds the
   properties an answer must have. Whether to say so there, once a second
   request shows the same.
