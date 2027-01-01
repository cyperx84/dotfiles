require("bar")
require("default")
require("bootstrap")
require("items")

-- Trigger initial workspace highlight — from the bash rc tail.
sbar.exec([[/bin/bash -c 'workspace=$(~/.config/sketchybar/plugins/wm.sh focused); ]] ..
  [[[ -z "$workspace" ] && workspace="1"; ]] ..
  [[sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE="$workspace"']])
