#!/usr/bin/env bash
# Config-only packages: bash, ghostty (as the default terminal) and starship.
set -e
source "$(dirname "$0")/lib.sh"

omarchy-pkg-add stow starship

[[ $(omarchy default terminal) == ghostty ]] || omarchy install terminal ghostty

stow_package bash
# No folding: ~/.config/ghostty must be a real dir so shared/ghostty (shaders)
# can link in beside our config. -R unfolds an install that predates shared/.
stow_package ghostty --no-folding -R
stow_shared_package ghostty
stow_package starship
