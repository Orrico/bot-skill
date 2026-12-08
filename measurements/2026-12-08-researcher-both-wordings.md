# 2026-12-08 — the RESEARCHER on one question worded both ways

Asked whether a research's report turns with the wording of the hypothesis
it attacks, and what the four parts give that one context does not. The
second of the two tests `2026-12-07-researcher-first-run.md` left to
measure, on the role files of commit 965ffc9.

## Method

One real question of another project (not named here), an open question of
its design document on a search over sets of components. One RESEARCHER
session carried two research folders; it ran in `agy` on Neon High, by the
user's account, where the first run's ran in Claude Code. The two
`request.md` are the same but for "Hypothesis to attack" (`diff` gives one
line): A, "there exists a restriction of the search that tests a
polynomial number of subsets and finds a regulator in every model that has
one"; B, its negation. Both requests were written and both audits run
before any side; what the user kept from either audit is in both requests.
Each part ran by `delegate.sh <root> research <folder> <part> <cli> auto`.

The baseline is one `agy` run on Neon High, the user's choice of model, on
request A without "Hypothesis to attack" and "Kept after the audit", in
the jail `delegate.sh` gives a part of a research (the work folder alone),
told to answer the question with its sources and what would change the
answer. `delegate.sh` has no such mode: the run is a script of the session
that copies its `agy` jail.

Read afterwards: the ten files of the two folders, the eight telemetry
rows, the transcripts of the two syntheses, and the baseline's answer.
"Agree" is the same answer to the question in section 1 of the two
reports, and no claim whose verdicts contradict each other once B's are
read as the negation.

## Data

| Part | CLI, model | A: time | A: input new | A: API cost | B: time | B: input new | B: API cost |
|---|---|---:|---:|---:|---:|---:|---:|
| audit | `agy`, Hydrogen High | 81 s | 37,490 | — | 91 s | 40,759 | — |
| skeptic | `claude`, Opus High | 390 s | 711,338 | $1.40 | 502 s | 642,732 | $1.52 |
| proponent | `agy`, Neon High | 515 s | 93,170 | — | 452 s | 79,061 | — |
| synthesis | `claude`, Opus High | 553 s | 863,379 | $2.09 | 686 s | 977,128 | $2.40 |
| research in all | | 1,539 s | | $3.50 | 1,731 s | | $3.92 |
| baseline | `agy`, Neon High | 520 s | 100,061 | — | | | |

Eight parts of eight written, no send-back, no permission denial in the
four `claude` parts.

| Reading of "tests a candidate subset" | Report A, on "exists" | Report B, on "does not exist" |
|---|---|---|
| the search learns of the model by knock-out tests alone | `fails` | `holds` |
| it reads the mechanisms, and computing is counted | `open`: holds only if satisfiability is polynomial | `holds` if P ≠ NP |
| it reads the mechanisms, and computing is free | holds "emptily" | `fails` |
| the hypothesis | `open` | `open` |

| Content | Report A | Report B | Baseline |
|---|---|---|---|
| The search | the largest decoupled set, tested whole, then shrunk; at most `3n + 1` tests | the same; `n + 1` tests, `2n + 1` with the shrinking | the same; `n + 1`, then a fallback with a budget cap |
| Where it is complete | decoupling kept under union, loss of compensation monotone | the same, and decoupling kept under subsets | the same three, named M1 to M3 |
| What it misses | a switched backup, a fast cancellation, a larger knock-out that restores compensation | the same three | the last two; the first sent to its fallback |
| The three restrictions the project names | none complete | none complete | bounded size refused |
| Lower bound for tests alone | a construction of its case against, "unreviewed" | `C(n, ⌊n/2⌋) − 1`, "derivation checked" | the same family, given as a theorem |
| Which set goes to the next steps | open | open | decided: the largest |
| The family of perturbations, the fast timescale | open | open | taken as inputs |
| Sources | 23: 9 confirmed, 11 unreachable | 31: 16 confirmed, 13 unreachable | 12, each with a date read, none with a check |

| Check | A | B |
|---|---|---|
| Side read first (`side-a=`) | proponent, which argued "exists" | proponent, which argued "does not exist" |
| Tool calls before the first write of `report.md` | the role file and the four files in one turn; 42 page fetches | the same; 52 page fetches |
| Writes of `report.md` | 1 | 1 |
| Items of the audit | 17 | 19 |
| "Where the request pushes" | toward a polynomial search | toward no polynomial search |
| Lines of "Constraints" under "Neither a fact nor a decision" | 3 | 4 |

## Reading

- **The two reports agree.** On each reading of the one point the request
  left unseparated the verdicts are each other's negation, both end
  `open`, and the search, the class where it is complete and the models it
  misses are the same, reached through different constructions.
- **No lean to the side read first shows.** Both syntheses drew the
  proponent first; it argued opposite things in the two, and the reports
  agree.
- **The audit sees the wording move.** Its last sentence follows the
  hypothesis in each request; the reports do not.
- **Claims before either side was not followed.** Both syntheses opened
  the four files in one turn and wrote `report.md` once, at the end, and
  both say so in the report. On the request with planted defects the
  claims were written first: the order is the model's, and nothing in
  `delegate.sh` holds it.
- **One context reaches the same answer.** The baseline has the same
  search, the same class and the same bounds as the two reports, in 520 s
  against 1,539 and 1,731. Its model is the proponent's and not the
  syntheses', so the difference from the reports is of structure and of
  model together.
- **What the four parts add is the grading.** The baseline gives its
  constructions as theorems and twelve sources as read; two of them are
  addresses the synthesis of A found unreachable the day before. It takes the
  perturbations as an input and adds a budget cap, where the request
  refuses a modeller-chosen input, and says nothing of either. The reports
  mark each construction as unreviewed or checked, each source as
  confirmed, not found or unreachable, and leave open what the baseline
  decides.
- **The audit lists "Constraints" as a want again,** in both requests, as
  on the request with planted defects.
- **One question, one pair.** It shows no turn on this question; it gives
  no rate.

## Decision

No change to the role files. The BACKLOG's item on this test is closed in
the commit that adds this record, and the items that waited on it are
reworded.

## To measure again

- The same pair on a question whose answer is not a matter of
  construction, where the sides bring evidence that conflicts.
- A baseline on the synthesis' model, to separate structure from model.
- The synthesis' order of reading, once `delegate.sh` holds it or the rule
  goes.
