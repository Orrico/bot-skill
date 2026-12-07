# 2026-12-07 — what a harvest proposed, and the numbers behind it

A harvest of project A (the baseline's letter) over fifteen closed rounds,
45 TASKs and 88 conversations, 2026-11-24 to 2026-12-06, proposed six
changes to the skill. This record holds the numbers each started from. The
skill at `4805ced` before the change.

## 1. Send-back causes since the checks became a list

**Question:** did the 21 numbered checks of 2026-11-19 lower the share of
`tests` among the causes (`2026-11-19-manager-checks.md`, "To measure
again")?

**Method:** `tools/sendback-causes.sh`'s pipeline over the fifteen rounds
of A closed since, five campaigns.

| Cause | Baseline (41) | These rounds (38) |
|---|---:|---:|
| `tests` | 18 | 12 |
| `rule` | — | 8 |
| `untried` | — | 4 |
| `dependents` | — | 4 |
| `data` | — | 0 |
| the TASK's causes together | 37 | 28 |
| `executor` | — | 9 |
| `environment` | — | 1 |

Every line of these rounds carries a cause of the set (none unclassified).

**Reading:** `tests` fell from 44 % to 32 % of the classified causes and
the TASK's causes from 90 % to 74 %; `executor` rose to 24 %, four of
its nine one rule (an abbreviated name). One project and 38
causes: a direction, not a rate. The rounds' reports name, for each
TASK-caused send-back, the check that would have caught it; seven checks
were sharpened from those lines.

## 2. One reader call over a large batch

**Question:** does one `READER` call hold for a harvest far past the sizes
of `2026-11-24-reader-cli.md` (18–32 KB)?

**Method:** `delegate.sh <root> reader <folder> claude auto` (Haiku High)
over A's 88 extracts, 684 KB; then the same call with `-g`, naming the
coverage gap and the 17 largest extracts to read whole, one at a time.
Telemetry of `delegate.sh`.

| Call | Time | Turns | Input new | Input cached | Output | Thinking | API cost | Candidates | Extracts with one |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| first | 369 s | 103 | 467,010 | 3,121,533 | 81,226 | 61,797 | $0.66 | 21 | 3 |
| sent back | 802 s | 61 | 509,030 | 9,699,229 | 184,127 | 133,727 | $1.15 | 232 | 49 |

Both answers passed `lessons.jq` (`[]`). Of the first 21 candidates, 19
came from one extract.

**Reading:** the shape check says nothing of coverage, and one call over
many extracts wrote the lessons of the one it read closest. The send-back
kept the 21 and added 211. What made the difference, the gap named or the
order to read one at a time, was not separated: one run of each.

## 3. Prose

**Method:** `tools/prose.sh <bot>`, before and after.

| File | Tokens before | After |
|---|---:|---:|
| `roles/manager/task.md` | 1,877 | 2,204 |
| `roles/MANAGER.md` | 3,383 | 3,452 |
| `roles/REVIEWER.md` | 2,161 | 2,232 |
| `roles/manager/learn.md` | 1,116 | 1,182 |
| `roles/READER.md` | 650 | 696 |
| `roles/BASE.md` | 2,363 | 2,377 |
| `roles/DEV.md` | 1,580 | 1,600 |
| `roles/WRITER.md` | 893 | 914 |
| `models.md` | 1,401 | 1,407 |

`task.md`, read on demand when a TASK is written, grew 17 %; the other
role files grew 0.6 % to 7.1 %.

## 4. What was tried, and what was not

`delegate.sh` ran end to end in a throwaway project with a stub in place
of `agy`, inside the real `bwrap` jail: an execution's row kept its
`executor_tmp`; a review of that TASK read the execution's log through the
folder given and could not write there; a review with `-g` kept its file
and logged `send_back: 1`, and was refused with no review written or for a
review by kind. No model ran: how a real reviewer and a real reader use
the new prompts is not measured.

## To measure again

- `tools/sendback-causes.sh` over the rounds closed after this change,
  against `tests` 12 and the TASK's causes 28 of 38.
- The next harvest's reader, first call: candidates by source against the
  extracts' sizes, with READER's rule of one extract at a time in force.
- A real review of an `agy` execution, and one sent back with `-g`, once
  each.
