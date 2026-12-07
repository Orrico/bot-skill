# 2026-12-07 — the RESEARCHER's first run on real models

Asked whether the role's mechanism holds outside the stand-in CLIs — the
order, each part apart, the web under `claude --restricted` and in `agy`'s
jail — and what one real research shows of the role files.

## Method

One research in this repository, `/bot <project> researcher "<question>"`,
on the BACKLOG's item about resuming an executor's session on a send-back.
The user gave the question; the RESEARCHER proposed the hypothesis. Each
part ran by `delegate.sh <root> research <folder> <part> <cli> auto`, at
the role files of commit 6f466bf. Read afterwards: the five files of the
research, `.bot/delegations.jsonl`, each delegate's `delegate.json`, the
transcripts of the two `claude` delegates and of the RESEARCHER's session.
`agy` keeps no transcript: its state is a `tmpfs` in the jail.

## Data

| Part | CLI, model | Time | Turns | Input new | Input cached | Output | Thinking | API cost |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| audit | `agy`, Hydrogen High | 73 s | 1 | 32,440 | 43,046 | 13,384 | 11,461 | — |
| skeptic | `claude`, Opus High | 283 s | 36 | 466,322 | 424,293 | 57,537 | 23,783 | $1.83 |
| proponent | `agy`, Neon High | 489 s | 1 | 95,660 | 585,367 | 28,045 | 17,606 | — |
| synthesis | `claude`, Opus High | 409 s | 49 | 457,357 | 466,427 | 70,921 | 41,150 | $2.23 |

Of the `claude` parts' new input, 330,754 and 299,910 tokens are Haiku's,
which reads the pages a search or a fetch brings. `agy` reports one turn
per run.

| Check | Result |
|---|---|
| Order, and the two `.bot/` commits | audit, skeptic, proponent, synthesis; request confirmed, report written |
| What the skeptic read | its role file and `request.md`; 13 searches, 18 pages |
| What the synthesis read | its role file and the four files; 41 pages, no search |
| Permission denials under `--restricted` | 0 in both `claude` parts |
| The request's `path:line` citations, checked by hand | 21 of 21 there, with the text cited |
| Sources of the sides | 21 (skeptic), 15 (proponent) |
| The synthesis' check of them | one `says otherwise`, three claims `not found` in their source, two cited paths wrong, all of the proponent's; one of the skeptic's known from a search summary alone |
| Rows of "Discarded" | 12: 9 of the proponent's, 3 of the skeptic's |
| Bridges kept | 0 of 3 |
| Audit items, and what the user decided | 14; all kept, by one "go on" |

## Reading

- **The mechanism holds.** Each part saw its folder alone, `claude` wrote
  its file and searched under `--restricted`, and the proponent in `agy`
  searched too, by what its file declares.
- **The synthesis is one context with both sides.** Its prompt named the
  skeptic's file first and it ran on the skeptic's model: the report
  takes the skeptic's reading of "tokens" and its letters. The verdicts
  rest on source checks, so a lean shows in the frame, not in them.
- **An audit shown as one table is not decided item by item.** The
  request's body did not change; the items reached the report only as
  "unverified".
- **"Constraints" as what the project has and lacks** gave candidates
  argued not to need what is missing, each walked on abstract cases; the
  synthesis discarded the three.
- **A source that does not open is not a source that says otherwise.**
  Two bridges list a DOI that answered 403 among the reasons they were
  discarded.
- **Read was written of pages not opened,** by both sides.
- **No part can check the request's facts:** the synthesis says so. They
  were right here, and nothing in the flow would have shown it otherwise.
- **The report's answer is `open`:** no send-back has been run in a
  resumed session. It names the measurement that decides it.

## Decision

Ten changes to the role, in the commit that adds this record: the
CHANGELOG's entry of 2026-12-07 lists them.

## To measure again

- The audit on a request with three planted defects, and the synthesis on
  a proponent's file with one bridge in words alone.
- One question with the hypothesis and with its negation: whether the two
  reports agree.
- Over several researches, the side the synthesis read first
  (`side-a=` in the telemetry row's `result`) against the side whose
  reading its report takes.
