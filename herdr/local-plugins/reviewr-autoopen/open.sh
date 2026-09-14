#!/usr/bin/env bash
# Open a reviewr split beside the root pane of a workspace, without taking focus.
#
#   open.sh          run by herdr on workspace.created, reads HERDR_PLUGIN_EVENT_JSON
#   open.sh <ws-id>  open one by hand for a workspace that already exists
#
# No-op when the workspace already has a reviewr pane or its directory is not a git repo.
set -uo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:${PATH:-}"
H="${HERDR_BIN_PATH:-herdr}"

ws="${1:-}"
if [ -z "$ws" ]; then
  ws=$(printf '%s' "${HERDR_PLUGIN_EVENT_JSON:-}" | jq -r '.data.workspace.workspace_id // empty' 2>/dev/null)
  [ -n "$ws" ] || exit 0
  # A worktree workspace also gets reviewr's own worktree.created hook. Let it land first,
  # so the check below sees its pane instead of stacking a second one.
  sleep 2
fi

panes_json=$("$H" pane list --workspace "$ws" 2>/dev/null) || exit 0

has_reviewr() {
  "$H" pane process-info --pane "$1" 2>/dev/null | jq -e '
    [.result.process_info.foreground_processes[]
      | select(((.argv0 // "") | split("/") | last) == "herdr-reviewr")] | length > 0' >/dev/null 2>&1
}

for p in $(printf '%s' "$panes_json" | jq -r '.result.panes[].pane_id'); do
  has_reviewr "$p" && exit 0
done

root=$(printf '%s' "$panes_json" | jq -r '.result.panes[0].pane_id // empty')
cwd=$(printf '%s' "$panes_json" | jq -r '.result.panes[0] | .foreground_cwd // .cwd // empty')
[ -n "$root" ] && [ -n "$cwd" ] || exit 0
git -C "$cwd" rev-parse --show-toplevel >/dev/null 2>&1 || exit 0

"$H" plugin pane open --plugin persiyanov.reviewr --entrypoint pane \
  --placement split --target-pane "$root" --direction right --cwd "$cwd" --no-focus >/dev/null
