#!/usr/bin/env bash
# One interface over whichever window manager is running (OmniWM or AeroSpace),
# so the bar, agent_jump and Hammerspoon don't care which one it is.
#
#   wm.sh name            omniwm | aerospace
#   wm.sh focused         focused workspace, e.g. 3
#   wm.sh windows         one line per window: id<TAB>pid<TAB>bundle<TAB>workspace<TAB>title
#   wm.sh focused-app     bundle id of the focused window
#   wm.sh workspace N     switch to workspace N
#   wm.sh focus ID        focus a window (id from `windows`), switching workspace
#
# Queries print nothing and fail when the window manager doesn't answer.
# The timeout is there because aerospace's CLI can hang on its socket.
set -o pipefail
PATH="/opt/homebrew/bin:$PATH"

if pgrep -x OmniWM >/dev/null 2>&1; then WM=omniwm; else WM=aerospace; fi
ask() { timeout -k 1 3 "$@" 2>/dev/null; }

case "$WM:$1" in
  *:name) echo "$WM" ;;

  omniwm:focused)
    ask omniwmctl query workspaces --current --fields raw-name |
      jq -er '.result.payload.workspaces[0].rawName' ;;
  omniwm:windows)
    ask omniwmctl query windows --sort mru --fields id,pid,app,workspace,title |
      jq -r '.result.payload.windows[] | [.id, .pid, .app.bundleId // "", .workspace.rawName // "", .title // ""] | @tsv' ;;
  omniwm:focused-app)
    ask omniwmctl query windows --focused --fields app |
      jq -er '.result.payload.windows[0].app.bundleId' ;;
  omniwm:workspace) ask omniwmctl command switch-workspace "$2" >/dev/null ;;
  omniwm:focus) ask omniwmctl window navigate "$2" >/dev/null ;;

  aerospace:focused) ask aerospace list-workspaces --focused ;;
  aerospace:windows)
    ask aerospace list-windows --all \
      --format '%{window-id}%{tab}%{app-pid}%{tab}%{app-bundle-id}%{tab}%{workspace}%{tab}%{window-title}' ;;
  aerospace:focused-app) ask aerospace list-windows --focused --format '%{app-bundle-id}' ;;
  aerospace:workspace) ask aerospace workspace "$2" ;;
  aerospace:focus) ask aerospace focus --window-id "$2" ;;

  *) echo "usage: wm.sh name|focused|windows|focused-app|workspace N|focus ID" >&2; exit 2 ;;
esac
