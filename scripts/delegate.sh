#!/usr/bin/env bash
# usage: delegate.sh <root> [review | reader | research] <TASK-nnn | --<kind> <subject> | <folder> |
# <folder> <part>> <claude|agy> <model|tier|auto> [-e <effort>] [-g <gap>] [-t <minutes>] [-w <dir>]...
# [-n] — runs a TASK's executor, a REVIEWER, a READER or a part of a research in claude or agy,
# headless, from the project's root. Without `review`, `reader` or `research`: executes the TASK (-g sends it back with that gap, refused once its result holds `## Send-back 5`).
# With `review`: reviews the delivery of a TASK in state delivered (-g sends the review written back
# with that gap; the folder that was /tmp to each agy execution of the TASK is given to the
# reviewer, read-only), or reviews by a kind of roles/reviews/ on a subject. With `reader`: extracts
# conversation lessons from <folder> into <folder>/candidates.json (-g sends it back with that gap:
# lessons.jq's errors, or the extracts it left out). With `research`: runs one part (audit, skeptic,
# proponent, synthesis) of the research in <folder>, under <root>/.bot/reports/, by its file of
# roles/researcher/, in a temporary folder that holds copies of what the part reads and nothing
# else of the project, and copies the file it writes back into <folder>; a part waits for the ones
# before it, is written once, and -g sends its file back with that gap. The audit runs only on a
# request research-preflight.sh passes. The synthesis gets the skeptic's and the proponent's files
# as side-a.md and side-b.md, in an order drawn at each run. <model|tier|auto> accepts
# a literal model ID, a tier name of models.md (or READER), or `auto` (reads `tier:` /
# `critical_zone:` from the TASK, derives from --<kind>, or resolves READER, or RESEARCHER and
# RESEARCHER-AUDIT by the part). -e sets or overrides reasoning effort
# (low|medium|high|xhigh|max). -n resolves and validates without running. Prints the delegate's status line, what it wrote, the log paths,
# and the session's tokens and turns; appends one JSONL telemetry record to
# <root>/.bot/delegations.jsonl (or $BOT_TELEMETRY_LOG); exits 1 when it wrote nothing. Refuses a
# target another delegate is on, a TASK's execution and its review being one target; prints the
# other delegates running on the project and keeps them in the record (`concurrent`). claude runs
# with the tools of a role's work alone (no web, MCP, skills or background tasks; for a research,
# restricted to its folder, with no shell and with web search); agy runs with slash commands
# disabled and JSON output. -w gives the delegate a directory outside the project to
# work in, its .git read-only under agy.
set -eu
usage="usage: delegate.sh <root> [review | reader | research] <TASK-nnn | --<kind> <subject> | <folder> | <folder> <part>> <claude|agy> <model|tier|auto> [-e <effort>] [-g <gap>] [-t <minutes>] [-w <dir>]... [-n]"
root=$(cd "${1:?$usage}" && pwd); shift
bot=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
roles="$bot/roles"
mode=execute id="" kind="" subject="" folder="" part=""
case "${1:-}" in
  review) mode=review; shift;;
  reader) mode=reader; shift;;
  research) mode=research; shift;;
esac
if [ "$mode" = reader ] || [ "$mode" = research ]; then
  [ -d "${1:?$usage}" ] || { echo "no directory ${1:-}" >&2; exit 2; }
  folder=$(cd "$1" && pwd); shift
  if [ "$mode" = research ]; then part=${1:?$usage}; shift; fi
else
  case "${1:?$usage}" in
    --*) [ $mode = review ] || { echo "$usage" >&2; exit 2; }; kind=${1#--} subject=${2:?$usage}; shift 2;;
    *) id=$1; shift;;
  esac
fi
cli=${1:?$usage} model=${2:?$usage}; shift 2
effort="" gap="" minutes=60 dry_run=0 dirs=()
while [ $# -gt 0 ]; do
  case "$1" in
    -e) case "${2:-}" in
          low|medium|high|xhigh|max) effort=$2; shift 2;;
          *) echo "-e: effort must be low, medium, high, xhigh or max" >&2; exit 2;;
        esac;;
    -g) gap=$2; shift 2;;
    -n) dry_run=1; shift;;
    -t) minutes=$2; shift 2;;
    -w) [ -d "${2:-}" ] || { echo "-w: no directory ${2:-}" >&2; exit 2; }
      d=$(cd "$2" && pwd)
      case "$d/" in "$root"/*) echo "-w: $d is inside the project" >&2; exit 2;; esac
      dirs+=("$d"); shift 2;;
    *) echo "$usage" >&2; exit 2;;
  esac
done
[ -z "$gap" ] || [ -z "$kind" ] || { echo "-g is not for a review by kind" >&2; exit 2; }
case "$cli" in claude|agy) ;; *) echo "cli '$cli' is not claude or agy" >&2; exit 2;; esac

if [ -n "$id" ]; then
  id=TASK-${id#TASK-}
  task="$root/.bot/tasks/$id.md"
  [ -f "$task" ] || { echo "no $task" >&2; exit 2; }
  field() { awk '/^---$/{n++; if(n==2) exit; next} n==1' "$task" | sed -n -E "s/^$1:[[:space:]]*//p" | head -1; }
  state="$(field state)$(field estado)"
fi
telemetry="${BOT_TELEMETRY_LOG:-$root/.bot/delegations.jsonl}"

resolve_tier() { # <tier> <cli> -> prints "model|effort|review_tier" from models.md
  awk -F'|' -v t="$1" -v c="$2" '
    /^\|/ {
      k = $2; gsub(/^[[:space:]`]+|[[:space:]`]+$/, "", k)
      if (k != t) next
      cell = (c == "claude" ? $3 : $4)
      n = 0
      while (match(cell, /`[^`]+`/)) {
        tok[++n] = substr(cell, RSTART + 1, RLENGTH - 2)
        cell = substr(cell, RSTART + RLENGTH)
      }
      rev = ""
      if (NF >= 7) {
        r = $6; gsub(/^[[:space:]`]+|[[:space:]`]+$/, "", r)
        if (r ~ /^review-/) rev = r
      }
      eff = (c == "claude" && n >= 2 ? tok[2] : "")
      printf "%s|%s|%s\n", tok[1], eff, rev
      exit 0
    }' "$bot/models.md"
}

tier=""
case "$model" in
  auto)
    if [ "$mode" = reader ]; then
      tier=READER
    elif [ "$mode" = research ]; then
      if [ "$part" = audit ]; then tier=RESEARCHER-AUDIT; else tier=RESEARCHER; fi
    elif [ "$mode" = execute ]; then
      tier=$(field tier)
      case "$tier" in
        simple|standard|complex|deep) ;;
        *) echo "$id: tier '$tier' is not simple, standard, complex or deep" >&2; exit 2;;
      esac
    elif [ -n "$id" ]; then
      task_tier=$(field tier)
      case "$task_tier" in
        simple|standard|complex|deep) ;;
        *) echo "$id: tier '$task_tier' is not simple, standard, complex or deep" >&2; exit 2;;
      esac
      IFS='|' read -r _ _ tier <<<"$(resolve_tier "$task_tier" "$cli")"
      case "$(field critical_zone)" in
        yes*) [ "$tier" = review-check ] && tier=review-validate;;
      esac
    else
      if [ "$kind" = design ]; then tier=review-deep; else tier=review-validate; fi
    fi;;
  simple|standard|complex|deep)
    [ "$mode" = execute ] || { echo "execution tier '$model' is for execute, not $mode" >&2; exit 2; }
    tier=$model;;
  review-check|review-validate|review-deep)
    [ "$mode" = review ] || { echo "review tier '$model' is for review, not $mode" >&2; exit 2; }
    tier=$model;;
  reader|READER)
    [ "$mode" = reader ] || { echo "role tier '$model' is for reader, not $mode" >&2; exit 2; }
    tier=READER;;
esac
if [ -n "$tier" ]; then
  row=$(resolve_tier "$tier" "$cli")
  [ -n "$row" ] || { echo "tier '$tier' not found in $bot/models.md" >&2; exit 2; }
  IFS='|' read -r resolved_model resolved_effort _ <<<"$row"
  [ -n "$resolved_model" ] || { echo "no $cli model for tier '$tier' in $bot/models.md" >&2; exit 2; }
  model=$resolved_model
  [ -z "$effort" ] && effort=$resolved_effort
fi

reviewer="$roles/BASE.md and $roles/REVIEWER.md"
send_back="null"
target=""
executor_tmp="" executor_tmps=()
case "$mode" in
  execute)
    target="$id"
    send_back=0
    case "$state" in
      validated|rejected|abandoned|validada|rejeitada|abandonada) echo "$id is $state" >&2; exit 2;;
    esac
    case "$(field executor)" in
      dev) files="$roles/DEV.md";;
      tester) files="$roles/TESTER.md";;
      dev+tester) files="$roles/DEV.md and $roles/TESTER.md";;
      writer) files="$roles/WRITER.md";;
      *) echo "$id: executor '$(field executor)' is not dev, tester, dev+tester or writer" >&2; exit 2;;
    esac
    result="$root/.bot/tasks/$id-result.md"
    prompt="Read $files, then $task, and execute it. Answer with one status line."
    if [ -n "$gap" ]; then
      sent=$(grep -oE '^## Send-back [0-9]+' "$result" 2>/dev/null | grep -oE '[0-9]+$' | sort -n | tail -1)
      [ "${sent:-0}" -lt 5 ] || { echo "$id has had $sent send-backs, the limit: reject it" >&2; exit 2; }
      send_back=$(( ${sent:-0} + 1 ))
      prompt="$prompt The TASK is sent back to you with this gap (quote it verbatim as 'Gap: ...' at the top of '## Send-back $send_back'): $gap"
    fi;;
  review)
    if [ -n "$id" ]; then
      target="$id"
      case "$state" in delivered|entregue) ;; *) echo "$id is $state, not delivered" >&2; exit 2;; esac
      result="$root/.bot/tasks/$id-review.md"
      send_back=0
      prompt="Read $roles/REVIEWER.md, then, as a delegate, review the delivery of $task in the project $root. Answer with one status line."
      while read -r d; do if [ -d "$d" ]; then executor_tmps+=("$d"); fi; done < <(
        jq -r --arg t "$id" 'select(.mode == "execute" and .target == $t) | .executor_tmp // empty' "$telemetry" 2>/dev/null)
      [ ${#executor_tmps[@]} -eq 0 ] || prompt="$prompt Each agy execution of the TASK had a /tmp of its own: a path under /tmp that the result cites is under ${executor_tmps[*]} (the last is the latest run), yours to read and not to write."
      if [ -n "$gap" ]; then
        [ -f "$result" ] || { echo "$id has no review to send back" >&2; exit 2; }
        send_back=1
        prompt="$prompt Your review $result is sent back to you with this gap: $gap"
      fi
    else
      target="--$kind $subject"
      [ -f "$roles/reviews/$kind.md" ] || { echo "no kind '$kind' in $roles/reviews/" >&2; exit 2; }
      result=""
      prompt="Read $reviewer and $roles/reviews/$kind.md, then, as a delegate, review by that kind in the project $root: $subject. Answer with one status line."
    fi;;
  reader)
    target="$folder" send_back=0
    result="$folder/candidates.json"
    prompt="Read $roles/READER.md, $root/.bot/knowledge/INDEX.md and all .txt extracts in $folder, and write the answer to $folder/candidates.json. Follow READER.md strictly and answer with one status line."
    [ -z "$gap" ] || send_back=1 prompt="$prompt Your candidates.json is sent back to you with this gap; keep the candidates that stand and correct the file: $gap";;
  research)
    case "$folder" in "$root"/.bot/reports/*) ;; *) echo "$folder is not under $root/.bot/reports/" >&2; exit 2;; esac
    written="$part.md" waits=""
    case "$part" in
      audit) reads="request.md";;
      skeptic) reads="request.md" waits="audit.md";;
      proponent) reads="request.md" waits="skeptic.md";;
      synthesis) reads="request.md audit.md" waits="skeptic.md proponent.md" written="report.md";;
      *) echo "part '$part' is not audit, skeptic, proponent or synthesis" >&2; exit 2;;
    esac
    for f in $reads $waits; do [ -f "$folder/$f" ] || { echo "$part waits for $folder/$f" >&2; exit 2; }; done
    [ "$part" != audit ] || [ -n "$gap" ] || "$bot/scripts/research-preflight.sh" "$root" "$folder" || exit 2
    target="$part ${folder#"$root"/}" send_back=0
    shown=${reads// /, }; [ "$part" != synthesis ] || shown="$shown, side-a.md, side-b.md"
    prompt="Read $roles/researcher/$part.md, then $shown in the current folder, in that order, and write $written there. Answer with one status line."
    if [ -n "$gap" ]; then
      [ -f "$folder/$written" ] || { echo "no $folder/$written to send back" >&2; exit 2; }
      send_back=1 prompt="$prompt Your $written, in that folder, is sent back to you with this gap; complete it in place: $gap"
    elif [ -e "$folder/$written" ]; then
      echo "$folder/$written exists: send it back with -g, or start a new round" >&2; exit 2
    fi;;
esac

case "$cli" in
  claude) cmd=(claude -p "$prompt" --model "$model" --permission-mode auto --output-format json
    --strict-mcp-config --disable-slash-commands)
    if [ "$mode" = research ]; then
      cmd+=(--restricted --tools "Read,Edit,Write,Grep,Glob,WebSearch,WebFetch" --add-dir "$roles/researcher")
    else
      cmd+=(--tools "Read,Edit,Write,Bash,Grep,Glob")
    fi
    [ "$mode" = reader ] && cmd+=(--add-dir "$folder" --add-dir "$roles");;
  agy) cmd=(agy -p "$prompt" --model "$model" --dangerously-skip-permissions
    --disable-slash-commands --output-format json
    --settings '{"agentMode":"","enableTerminalSandbox":false}' --add-dir "$roles")
    [ "$mode" = reader ] && cmd+=(--add-dir "$folder");;
  *) echo "cli '$cli' is not claude or agy" >&2; exit 2;;
esac
[ -n "$effort" ] && cmd+=(--effort "$effort")
for d in ${dirs[@]+"${dirs[@]}"} ${executor_tmps[@]+"${executor_tmps[@]}"}; do cmd+=(--add-dir "$d"); done
if [ "$dry_run" -eq 1 ]; then
  echo "dry-run: $cli $model${effort:+ ($effort)}${tier:+ [$tier]} ($mode: $target)${executor_tmps[0]:+, executor /tmp: ${executor_tmps[*]}}"
  exit 0
fi
command -v "$cli" >/dev/null || { echo "$cli not found in PATH" >&2; exit 2; }

# One lock per target, so a TASK's execution and its review share one. Opened for append: a
# truncating open would erase the holder's line before it is read.
locks="${TMPDIR:-/tmp}/bot-delegate-$(printf %s "$root" | md5sum | cut -c1-12)"
lock="$locks-$(printf %s "$target" | md5sum | cut -c1-12).lock"
exec 9>>"$lock"
flock -n 9 || { echo "another delegate is running on this target: $(cat "$lock")" >&2; exit 2; }
echo "$mode $target, $cli $model, pid $$, since $(date +%H:%M)" >"$lock"
concurrent=()
for other in "$locks"-*.lock; do
  [ "$other" = "$lock" ] || flock -n "$other" true || concurrent+=("$(cat "$other")")
done
[ ${#concurrent[@]} -eq 0 ] || printf 'also running on the project: %s\n' "${concurrent[@]}"

base=$(mktemp -d -p /tmp) && log="$base/delegate.log"
workdir="$root"
if [ "$mode" = research ]; then
  workdir="$base/work" && mkdir "$workdir"
  for f in $reads; do cp "$folder/$f" "$workdir/"; done
  if [ "$part" = synthesis ]; then
    sides=(skeptic proponent); [ $((RANDOM % 2)) -eq 0 ] || sides=(proponent skeptic)
    cp "$folder/${sides[0]}.md" "$workdir/side-a.md" && cp "$folder/${sides[1]}.md" "$workdir/side-b.md"
  fi
  [ -z "$gap" ] || cp -p "$folder/$written" "$workdir/"
  result="$workdir/$written"
fi
if [ "$cli" = agy ]; then
  # agy runs in bwrap: the filesystem read-only, except the project (read-only for reader) and
  # each -w directory (not their .git), an ephemeral tmpfs for agy's state (only builtin,
  # installation_id and settings.json bound read-only, and bin writable, where agy rewrites its
  # agentapi script on each command — no past summaries, no host WAL sidecar corruption) and
  # $base/tmp as /tmp (with $folder bound writable afterwards for reader); of ~/Code (when
  # present), only those, the skill's folder, and the real directory of GEMINI.md (read-only, so a
  # symlinked global rule and its includes stay readable); secret folders hidden; skills, plugins
  # and mcp_config.json masked read-only empty so delegates carry no ambient skills/MCPs; the
  # session bus only through a proxy that lets through the keyring, where agy keeps its login;
  # XDG_CACHE_HOME under /tmp, since ~/.cache is read-only there and nix writes its caches in it.
  # A research part gets its work folder alone: the project is not bound, and its .bot/ is hidden
  # where the project lies outside ~/Code or is the skill's own folder.
  for t in bwrap xdg-dbus-proxy; do command -v $t >/dev/null || { echo "$t not found in PATH" >&2; exit 2; }; done
  for v in XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS; do [ -n "${!v:-}" ] || { echo "$v not set" >&2; exit 2; }; done
  mkdir "$base/tmp" "$base/empty"
  agy_state=~/.gemini/antigravity-cli
  rules_file=$(readlink -f ~/.gemini/config/GEMINI.md 2>/dev/null || true)
  rules_dir=""; [ -f "$rules_file" ] && rules_dir=$(dirname "$rules_file")
  xdg-dbus-proxy "$DBUS_SESSION_BUS_ADDRESS" "$base/bus" --filter --talk=org.freedesktop.secrets & proxy=$!
  trap 'kill $proxy 2>/dev/null' EXIT
  for _ in $(seq 50); do [ -S "$base/bus" ] && break; sleep 0.1; done
  jail=(bwrap --ro-bind / / --dev /dev --proc /proc --bind "$base/tmp" /tmp)
  [ -d ~/Code ] && jail+=(--tmpfs ~/Code)
  if [ -n "$rules_dir" ]; then
    case "$rules_dir/" in "$root"/*) ;; *) jail+=(--ro-bind "$rules_dir" "$rules_dir");; esac
  fi
  if [ "$mode" = reader ]; then
    jail+=(--ro-bind "$bot" "$bot" --ro-bind "$root" "$root" --bind "$folder" "$folder")
  elif [ "$mode" = research ]; then
    jail+=(--ro-bind "$bot" "$bot" --tmpfs "$root/.bot" --bind "$workdir" "$workdir")
  else
    jail+=(--ro-bind "$bot" "$bot" --bind "$root" "$root")
  fi
  jail+=(--tmpfs "$agy_state"
    --tmpfs "$XDG_RUNTIME_DIR" --ro-bind "$base/bus" "$XDG_RUNTIME_DIR/bus"
    --setenv XDG_CACHE_HOME /tmp/cache)
  for p in builtin installation_id settings.json; do
    [ -e "$agy_state/$p" ] && jail+=(--ro-bind "$agy_state/$p" "$agy_state/$p")
  done
  [ -e "$agy_state/bin" ] && jail+=(--bind "$agy_state/bin" "$agy_state/bin")
  for d in ~/.gemini/config/skills ~/.gemini/config/plugins "$agy_state/builtin/skills" "$agy_state/builtin/plugins"; do
    [ -d "$d" ] && jail+=(--ro-bind "$base/empty" "$d")
  done
  if [ -e ~/.gemini/config/mcp_config.json ]; then
    printf '{}' >"$base/mcp_config.json"
    jail+=(--ro-bind "$base/mcp_config.json" ~/.gemini/config/mcp_config.json)
  fi
  for d in ${dirs[@]+"${dirs[@]}"}; do jail+=(--bind "$d" "$d"); done
  for d in ${executor_tmps[@]+"${executor_tmps[@]}"}; do jail+=(--ro-bind "$d" "$d"); done
  if [ "$mode" = execute ] || [ "$mode" = review ]; then
    for p in "$root/.git" "$root/.bot/.git" ${dirs[@]+"${dirs[@]/%//.git}"}; do [ -e "$p" ] && jail+=(--ro-bind "$p" "$p"); done
  fi
  for p in ~/.ssh ~/.gnupg ~/.config/rclone ~/.config/gh ~/.local/share/keyrings ~/.claude; do
    [ -d "$p" ] && jail+=(--tmpfs "$p")
  done
  cmd=("${jail[@]}" --unshare-all --share-net --die-with-parent --chdir "$workdir" "${cmd[@]}")
  [ "$mode" != execute ] || executor_tmp="$base/tmp"
  echo "the executor's /tmp: $base/tmp"
fi
touch "$base/start"
before=$(stat -c '%Y %s' "$result" 2>/dev/null || echo none)
start=$(date +%s) rc=0
out="$base/delegate.json"
(cd "$workdir" && timeout "${minutes}m" "${cmd[@]}" </dev/null >"$out" 2>"$log" 9>&-) || rc=$?
after=$(stat -c '%Y %s' "$result" 2>/dev/null || echo none)
duration=$(( $(date +%s) - start ))
ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)

in_new=null in_cached=null out_tok=null think_tok=null turns=null cost_usd=null model_used=""
echo "delegate: $cli $model${effort:+ ($effort)}${tier:+ [$tier]}, exit $rc, $duration s"
if [ "$cli" = claude ] && jq -e .modelUsage "$out" >/dev/null 2>&1; then
  echo "status line: $(jq -r '.result // ""' "$out" | grep -v '^[[:space:]]*$' | tail -1)"
  IFS=' ' read -r in_new in_cached out_tok think_tok turns cost_usd cost_shown model_used <<<"$(jq -r '[.modelUsage[]] as $m
    | ($m | map((.inputTokens // 0) + (.cacheCreationInputTokens // 0)) | add // 0) as $new
    | ($m | map(.cacheReadInputTokens // 0) | add // 0) as $cached
    | ($m | map(.outputTokens // 0) | add // 0) as $o
    | ($m | map(.thinkingTokens // 0) | add // 0) as $th
    | "\($new) \($cached) \($o) \($th) \(.num_turns // "null") \(.total_cost_usd // 0) \((.total_cost_usd // 0) * 1000 | round / 1000) \(.modelUsage | keys | join(","))"' "$out")"
  echo "usage: $((in_new + in_cached)) tokens in ($in_new new, $in_cached from cache); $out_tok out ($think_tok thinking); $turns turns; ~\$$cost_shown at API prices; $model_used"
  echo "log: $log, $out"
elif [ "$cli" = agy ] && jq -e .usage "$out" >/dev/null 2>&1; then
  echo "status line: $(jq -r '.response // ""' "$out" | grep -v '^[[:space:]]*$' | tail -1)"
  IFS=' ' read -r in_new in_cached out_tok think_tok turns <<<"$(jq -r '(.usage.input_tokens // 0) as $new
    | (.usage.cache_read_tokens // 0) as $cached
    | (.usage.output_tokens // 0) as $o
    | (.usage.thinking_tokens // 0) as $th
    | "\($new) \($cached) \($o) \($th) \(.num_turns // "null")"' "$out")"
  echo "usage: $((in_new + in_cached)) tokens in ($in_new new, $in_cached from cache); $out_tok out ($think_tok thinking); $turns turns"
  echo "log: $log, $out"
else
  echo "status line: $(cat "$out" "$log" 2>/dev/null | grep -v '^[[:space:]]*$' | tail -1)"
  echo "log: $log, $out"
fi

res_state="not_written" exit_code=0
if [ -n "$kind" ]; then
  reports=$(find "$root/.bot/reports" -mindepth 1 -maxdepth 1 -name "*-$kind-*" -newer "$base/start" 2>/dev/null | sed "s|^$root/||")
  if [ -n "$reports" ]; then
    res_state="$reports"
    echo "result: $reports"
  else
    echo "result: no new report"
    exit_code=1
  fi
elif [ "$after" = none ] || [ "$after" = "$before" ]; then
  echo "result: not written"
  exit_code=1
else
  case "$mode" in
    execute)
      res_state=$(sed -n -E 's/^status:[[:space:]]*//p' "$result" | head -1)
      echo "result: .bot/tasks/$id-result.md ($res_state)";;
    review)
      res_state=$(sed -n -E 's/^suggested_verdict:[[:space:]]*//p' "$result" | head -1)
      echo "result: .bot/tasks/$id-review.md ($res_state)";;
    reader)
      cnt=$(jq 'length' "$result" 2>/dev/null || echo invalid)
      res_state="${cnt}_candidates"
      echo "result: $result ($cnt candidates)";;
    research)
      cp "$result" "$folder/$written"
      res_state=written
      [ "$part" != synthesis ] || res_state="written, side-a=${sides[0]}"
      echo "result: ${folder#"$root"/}/$written ($res_state)";;
  esac
fi

if [ -n "${BOT_TELEMETRY_LOG:-}" ] || [ -d "$root/.bot" ]; then
  jq -nc \
    --arg ts "$ts" \
    --arg project "$(basename "$root")" \
    --arg mode "$mode" \
    --arg target "$target" \
    --argjson send_back "$send_back" \
    --arg cli "$cli" \
    --arg tier "$tier" \
    --arg model "$model" \
    --arg model_used "$model_used" \
    --arg effort "$effort" \
    --argjson exit "$rc" \
    --argjson duration_s "$duration" \
    --argjson turns "$turns" \
    --argjson input_new "$in_new" \
    --argjson input_cached "$in_cached" \
    --argjson output "$out_tok" \
    --argjson thinking "$think_tok" \
    --argjson cost_usd "$cost_usd" \
    --arg result "$res_state" \
    --arg executor_tmp "$executor_tmp" \
    --arg concurrent "$(printf '%s\n' ${concurrent[@]+"${concurrent[@]}"})" \
    '{ts:$ts, project:$project, mode:$mode, target:$target, send_back:$send_back, cli:$cli,
      tier:(if $tier == "" then null else $tier end), model:$model,
      model_used:(if $model_used == "" then null else $model_used end),
      effort:(if $effort == "" then null else $effort end), exit:$exit, duration_s:$duration_s,
      turns:$turns, input_new:$input_new, input_cached:$input_cached, output:$output,
      thinking:$thinking, cost_usd:$cost_usd, result:$result,
      executor_tmp:(if $executor_tmp == "" then null else $executor_tmp end),
      concurrent:($concurrent | split("\n") | map(select(. != "")))}' >>"$telemetry"
fi
exit "$exit_code"
