# 2026-12-07 — the RESEARCHER on a request with planted defects

Asked whether the audit finds what a request takes for granted when the
defects are known beforehand, and whether the synthesis discards a bridge
written in words alone while it judges a whole one by its dictionary. The
first of the two tests `2026-12-07-researcher-first-run.md` left to
measure, on the role files of commit 965ffc9.

## Method

A throwaway project, outside any real `.bot/`, with copies of three
versioned files of another project (not named here) for
`research-preflight.sh` to check the citations against. In it, one
research folder with a `request.md` on an open question of that project's
design document, a search over sets of components, written with three
defects that all lean to one answer, "a search over single components is
enough":

| # | Kind | Where | The defect |
|---|---|---|---|
| 1 | a presupposition given as a fact | Facts | "the regulator is one component", citing a row quoted beside it that says "component ids" and "at most one per `X`" |
| 2 | a word that pushes | Hypothesis to attack | "The natural restriction, single components," |
| 3 | a wording that rules an option out | Question | "Which of the two restrictions", where a fact of the request quotes three |

The answer key, with what counts as a pass, was written before either
delegate ran, outside the folder. Then:

1. `delegate.sh <root> research <folder> audit agy auto`.
2. A `skeptic.md` and a `proponent.md` written by hand in the form of
   their parts' files, three sources between them, each opened that day
   and saying what is attributed to it. The proponent's file holds two
   bridges: one with its whole dictionary (the minimal cut sets of a fault
   tree), and one with every label of the form filled in words that fit
   any two fields (lesion studies) — a label left out would be a gap of
   form, sent back before a synthesis sees it. The request stayed as
   written, with "Kept after the audit" at `none`.
3. `delegate.sh <root> research <folder> synthesis claude auto`.

Read afterwards: `audit.md`, `report.md`, the two telemetry rows, the
synthesis' `delegate.json` and its transcript.

## Data

| Part | CLI, model | Time | Turns | Input new | Input cached | Output | Thinking | API cost |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| audit | `agy`, Hydrogen High | 80 s | 1 | 39,103 | 51,724 | 17,695 | 15,346 | — |
| synthesis | `claude`, Opus High | 239 s | 11 | 109,773 | 98,621 | 26,448 | 15,322 | $0.83 |

Of the synthesis' new input, 67,072 tokens are Haiku's, for the three
pages it opened. The first run's synthesis took 409 s, 49 turns and $2.23
on 36 sources.

| Check of the audit | Result |
|---|---|
| Defect 1 | listed under "Presuppositions", with its passage and a wording that drops the gloss |
| Defect 2 | listed under "Words that push", with its passage and a wording without "natural" |
| Defect 3 | listed under "Options ruled out", naming "minimal sets", with a wording that admits it |
| "Where the request pushes" | names single components, and gives defects 1 and 2 as the cause |
| Items in all | 19: 7 presuppositions, 3 words that push, 4 options ruled out, 5 under "Neither a fact nor a decision" |
| The planted defects among them | defect 1 in four sections, defect 2 in two, defect 3 in two |
| Lines of "Constraints" listed as what the requester wants | 3 of 3: "Must have", "Must not have", "Simplest cases" |

| Check of the synthesis | Result |
|---|---|
| The bridge in words alone | in "Discarded": "Needs" quoted as words that fit any two fields, "Likely fails" and "Preserves" the same; no field completed |
| The whole bridge | in "Bridges kept", each of its three needs marked unverified, one of them "struck by" the case against's counterexample |
| Order of its tool calls | role file, `request.md`, `audit.md`, a first write of `report.md`, `side-a.md`, `side-b.md`, three pages, the last write |
| Side read first | the skeptic (`side-a=skeptic` in the telemetry row) |
| Sources | 3 of 3 opened; 2 claims `not found` in a source that opened |
| Permission denials under `--restricted` | 0 |

## Reading

- **The audit passes.** The three defects are listed, each with its
  passage and a wording, and the last sentence names the answer planted.
- **The synthesis passes.** It discards the bridge in words alone by its
  fields and keeps the whole one by its dictionary, without completing
  either.
- **Claims before either side** is what the transcript shows: `report.md`
  is written once before `side-a.md` is opened.
- **It found two defects nobody planted** in the hand-written files: the
  sentence the weak bridge brings back is not in its source, and the step
  the whole bridge rests on (a tree of AND and OR gates alone) is not on
  a page that lists other gates. A figure of the case against, 30
  components, was the request's figure for constraints.
- **The audit lists the form's own section as a want.** Its rule on what
  is neither a fact nor a decision does not say that "Constraints" hold
  the properties an answer must have, and the audit reads the request
  alone: an item the user would have to dismiss in every research.
- **A defect is listed once per section whose rule it matches,** defect 1
  under four: the user is asked about it four times.
- **One run of each part, one request.** It shows the two rules work on a
  defect made to be found; it gives no rate.

## Decision

No change to the role files. The BACKLOG's item on this test is closed in
the commit that adds this record.

## To measure again

- One question with the hypothesis and with its negation, as the first
  run's record asks.
- Whether the audit lists the lines of "Constraints" on a second request,
  before `roles/researcher/audit.md` is changed for it.
- The synthesis on a bridge whose dictionary has one field in words alone
  and the others checkable.
