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

## Decide

4. **A goal gate for AUTO in Claude Code.** `/goal` with the campaign's
   completion conditions, and an exit when all that is left is blocked, so
   that a separate evaluator, not the model, decides the run may stop.
   Waits on a design decision; `agy` has no equivalent.
5. **A spend cap per TASK.** `--max-budget-usd` caps a `claude -p` run;
   untested on a subscription. If it holds, `delegate.sh` could take one.
6. **Session resume on send-backs (`delegate.sh -g`).** Persist the session
   ID per TASK (and for `agy`, bind a per-TASK state directory under `/tmp`
   instead of `--tmpfs`, keeping host WAL isolation) and pass `--resume`
   (`claude`) or `--conversation` (`agy`) on `-g` when CLI and model match,
   falling back to a fresh session on escalation, CLI change or missing
   state.
7. **The audit on a request's "Constraints".** On three requests of three
   the audit listed lines of "Constraints" under "Neither a fact nor a
   decision", as what the requester wants
   (`measurements/2026-12-07-researcher-planted-defects.md`,
   `measurements/2026-12-08-researcher-both-wordings.md`):
   `roles/researcher/audit.md` does not say that the section holds the
   properties an answer must have. Whether to say so there.
8. **A research run as a delegation.** A research needs a session of its
   own with the user: the RESEARCHER is taken alone, and the user picks the
   hypothesis, decides each item of the audit and confirms the request.
   For a MANAGER or an ARCHITECT to ask for one, three things take the
   user's place: who gives the hypothesis, what answers the audit (each
   wording it proposes applied, or each item kept as unverified), and what
   approves the three delegations after it (AUTO's window, a round's
   confirmation). The risk is the asker's framing reaching the parts
   through the hypothesis with nobody outside it to see it. On one
   question the two wordings gave reports that agree
   (`measurements/2026-12-08-researcher-both-wordings.md`): one pair, and
   no rate.
9. **When a MANAGER or an ARCHITECT suggests a research.** Both know the
   RESEARCHER from BASE's table of roles, and neither has a rule for
   naming it: one line in each, to suggest the command to the user and
   not to run it. A research spends the dearest models of both CLIs, so
   the line carries when one pays: a statement that can turn out false,
   an answer that depends on knowledge outside the repository, no
   measurement or test in the project that would decide it, and a wrong
   decision that costs more than the research — what later work is built
   on. No count of researches per period: the user's approval already
   holds that. On one question a single context reached the answer of
   the two reports in a third of the time, without their grading of
   sources and of what stays open
   (`measurements/2026-12-08-researcher-both-wordings.md`): a research
   pays where that grading is what the decision needs.
10. **The synthesis' claims before either side.**
    `roles/researcher/synthesis.md` asks for the claims written from the
    request and the audit before a side is opened; two syntheses of three
    opened the four files in one turn and wrote the report once
    (`measurements/2026-12-08-researcher-both-wordings.md`). The order is
    a rule in prose, where the separation of the parts is held by
    `delegate.sh`. Either the script runs the synthesis in two calls, the
    first with the request and the audit alone, or the rule goes: on the
    one pair measured, reports written without it did not lean to the
    side read first.
