#!/usr/bin/env bash
# Claude Code SessionStart hook.
#
# Tells every session that is NOT the first mate, and not one of its crewmates,
# whether a first mate is live and reachable - so substantial work gets routed
# to the crew instead of being ground out solo. Stdout becomes session context.
#
# Read-only and bounded. Every path exits 0 on purpose: a SessionStart hook that
# exits non-zero blocks session initialization.
set -u

FM_ROOT="${FM_ROOT:-$HOME/Desktop/Projects/firstmate}"

# Where this session actually is. CLAUDE_PROJECT_DIR is the project root when
# Claude Code sets it; PWD is the fallback.
root="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(cd "$root" 2>/dev/null && pwd -P)" || exit 0
fm_root="$(cd "$FM_ROOT" 2>/dev/null && pwd -P)" || exit 0

# Stay silent inside firstmate's own territory. The distro owns session start
# there via bin/fm-sessionstart-nudge.sh, and a crewmate reports to the first
# mate rather than relaying to it.
case "$root/" in
  "$fm_root"/*)          exit 0 ;;
  "$HOME"/.treehouse/*)  exit 0 ;;
esac

# Any other firstmate-shaped home (a secondmate, a firstmate worktree) and the
# no-mistakes gate agent are equally off limits.
[ -n "${NO_MISTAKES_GATE:-}" ] && exit 0
[ -f "$root/bin/fm-session-start.sh" ] && exit 0
[ -f "$root/.fm-secondmate-home" ] && exit 0

command -v herdr >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0

agents="$(herdr agent list 2>/dev/null)" || exit 0
hit="$(printf '%s' "$agents" | jq -r --arg root "$fm_root" '
  [ .result.agents[]? | select(.cwd == $root) ][0]
  | if . == null then empty else "\(.pane_id) \(.agent_status)" end
' 2>/dev/null)"

if [ -n "$hit" ]; then
  pane="${hit%% *}"
  status="${hit##* }"
  printf 'firstmate: a first mate is live (herdr pane %s, status %s).\n' "$pane" "$status"
  printf 'Route substantial, multi-step, or parallel work to it rather than doing it here - load the `firstmate` skill for the relay procedure. Quick questions and single edits stay in this session.\n'
else
  printf 'firstmate: no primary session is live.\n'
  printf 'Substantial work still belongs with the crew - load the `firstmate` skill to check the session lock and start one.\n'
fi

exit 0
