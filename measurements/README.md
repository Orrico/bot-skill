# Measurements

What was measured about the skill, so the next optimization starts from
numbers and can run the same method again. Nothing here is read by `/bot`.

| Record | Holds |
|---|---|
| [`2026-11-19-baseline.md`](2026-11-19-baseline.md) | closed rounds against `round-close.sh`; the causes of send-backs; the fixed context of a delegate and what the lean flags save; a lean delegate on a real TASK; the placeholder check; the prose a model reads |
| [`2026-11-19-manager-checks.md`](2026-11-19-manager-checks.md) | MANAGER §4 as 21 numbered checks: the prose before and after, and the send-back causes to compare |
| [`2026-11-19-roles-review.md`](2026-11-19-roles-review.md) | the other roles by who reads what: a delegated review reading REVIEWER alone, before and after; the prose of each file changed |
| [`2026-11-22-models-and-prose.md`](2026-11-22-models-and-prose.md) | calibrated execution/review tiers, `claude --effort` and `agy` JSON probes, `roles/manager/task.md` on demand and instruction deduplication: prose before and after |
| [`2026-11-22-agy-lean.md`](2026-11-22-agy-lean.md) | fixed context of an `agy` delegate: plain vs `--disable-slash-commands` vs `bwrap` masking skills, plugins and `mcp_config.json` |
| [`2026-11-22-base-and-writer.md`](2026-11-22-base-and-writer.md) | `BASE.md` concision pass (−33.6%) and `WRITER.md` generalization (−19.6%, zero 80-col violations across `roles/`): prose before and after |
| [`2026-11-24-reader-cli.md`](2026-11-24-reader-cli.md) | `READER` on Haiku High vs 3.8 Flash High over the same extracts: time, tokens, cost and candidates |
| [`2026-12-07-harvest-proposals.md`](2026-12-07-harvest-proposals.md) | send-back causes of 15 rounds since the checks became a list; one `READER` call over 88 extracts and its send-back; the prose of the files a harvest's proposals changed |
| [`2026-12-07-researcher-first-run.md`](2026-12-07-researcher-first-run.md) | one research on real models: time, tokens and cost of each part, what each delegate read, the sources checked, and what the run changed in the role |
| [`2026-12-07-researcher-planted-defects.md`](2026-12-07-researcher-planted-defects.md) | the audit on a request with three planted defects and the synthesis on a hand-written case for with one bridge in words alone: what each found, time, tokens and cost |
| [`2026-12-08-researcher-both-wordings.md`](2026-12-08-researcher-both-wordings.md) | one question researched with a hypothesis and with its negation, and answered by one context as the baseline: the verdicts side by side, what the reports add, time, tokens and cost of each part |

## Tools

Each reads only, unless its line says otherwise.

| Tool | Measures |
|---|---|
| [`tools/closed-rounds.sh`](tools/closed-rounds.sh) `<root>` | `round-close.sh` on every closed round of a project, its lines counted by kind |
| [`tools/sendback-causes.sh`](tools/sendback-causes.sh) `<root>...` | the causes of send-backs, by the closed set |
| [`tools/delegate-usage.sh`](tools/delegate-usage.sh) `<transcripts dir>...` | each delegate session: requests, fixed context, input, output, fixed share |
| [`tools/fixed-context.sh`](tools/fixed-context.sh) `<root> [model]` | the input of a one-word `claude -p`, full and lean — **spends two short calls of the user's quota** |
| [`tools/fixed-context-agy.sh`](tools/fixed-context-agy.sh) `<root> [model]` | the input of a one-word `agy -p`, full and masked in `bwrap` — **spends two short calls of the user's quota** |
| [`tools/prose.sh`](tools/prose.sh) `<bot>` | per file a model reads: tokens, formatting share, long sentences |

## A new record

- One file per session of measurement, `YYYY-MM-DD-<subject>.md`; a record is
  not edited after it is written, except to mark an error, said so in it.
- Each measurement gives its question, its method (the tool or command), the
  data, its reading, the decision it informed with the commit, and what to
  measure again.
- Projects are named by letter, A, B, C, as in the baseline: this repository
  is public, and a private project's name does not enter it.
- A correction of a method is written down with what it changed in the
  numbers, as the baseline's section 3 does.
