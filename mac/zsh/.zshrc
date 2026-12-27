# ============================================================================
# ZSH CONFIGURATION
# ============================================================================
# Author: cyperx (https://github.com/cyperx84)
# Purpose: Zsh shell configuration with aliases, functions, and integrations
# ============================================================================

unsetopt PROMPT_SP
ENABLE_CORRECTION="false"
HIST_STAMPS="dd/mm/yy"
INSTALLER_NO_MODIFY_PATH=1

# Keep PATH deduplicated even when installers or parent processes add the same
# directory repeatedly. In zsh, PATH and the `path` array remain synchronized.
typeset -U path PATH

# Ghostty launched from inside a herdr pane (e.g. by an agent) hands that pane's
# environment to every window, so `herdr` refuses to start as "nested". Real herdr
# panes have TERM_PROGRAM=herdr; under ghostty these variables are always stale.
if [[ $TERM_PROGRAM == ghostty && -n $HERDR_ENV ]]; then
  unset -m 'HERDR_*' 'CLAUDECODE' 'CLAUDE_*'
fi

# ----------------------------------------------------------------------------
# HISTORY
# Without this block /etc/zshrc:17-18 wins: HISTSIZE=2000 / SAVEHIST=1000, so the
# file sat permanently trimmed to ~1000 lines (a week of work). zsh also only
# flushes on a CLEAN exit, so any pane herdr killed lost its whole session.
# INC_APPEND_HISTORY writes each command as it runs — nothing is lost to a killed
# pane — while keeping up-arrow pane-local. Swap it for SHARE_HISTORY if you want
# every herdr pane's commands interleaved into every other pane's up-arrow.
# ----------------------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=200000
SAVEHIST=200000
setopt EXTENDED_HISTORY        # record timestamps (enables `fc -li`)
setopt INC_APPEND_HISTORY      # write as each command runs, not at shell exit
setopt HIST_IGNORE_ALL_DUPS    # keep only the most recent copy of a command
setopt HIST_IGNORE_SPACE       # leading space = do not record (secrets, one-offs)
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY             # !! expands into the buffer instead of firing blind

# Ensure proper prompt formatting in tmux
setopt PROMPT_SUBST
setopt TRANSIENT_RPROMPT

export LC_ALL=en_US.UTF-8

# Ghostty terminfo (includes tmux-direct, xterm-ghostty, etc.)
export TERMINFO_DIRS="$TERMINFO_DIRS:/Applications/Ghostty.app/Contents/Resources/terminfo"

# Enhanced terminal detection for Ghostty.
# Inside tmux, DO NOT override TERM — tmux sets it per-pane from its own
# `default-terminal` (tmux-256color, see .tmux.conf). Forcing TERM=tmux-direct
# here made Yazi load the tmux-direct terminfo and send DA1/DSR startup probes
# tmux wouldn't answer as expected → "Terminal response timeout" (TRT).
# Truecolor is unaffected: COLORTERM=truecolor + tmux's RGB terminal-features.
if [ -z "$TMUX" ]; then
    if [ "$TERM_PROGRAM" = "ghostty" ]; then
        export TERM="xterm-ghostty"
    else
        export TERM="xterm-256color"
    fi
fi

export COLORTERM="truecolor"

# Node CLIs (Ink-based TUIs) ignore terminfo and only check env vars; inside
# tmux they often downgrade to 256-color despite COLORTERM=truecolor.
# FORCE_COLOR helps SOME of them. NOTE: Claude Code ignores FORCE_COLOR and
# downgrades whenever it sees $TMUX — that's handled by the `claude` alias
# below (env -u TMUX), which is the only thing that restores its 24-bit colors.
[ -n "$TMUX" ] && export FORCE_COLOR=3

# Preserve TERM_PROGRAM in tmux (Ghostty sets this before tmux starts)
[ -n "$TMUX" ] && [ "$TERM_PROGRAM" = "ghostty" ] && export TERM_PROGRAM="ghostty"

export GPG_TTY=$(tty)

# ----------------------------------------------------------------------------
# Per-machine identity — SINGLE SOURCE: ~/.config/machine-accent.sh maps the
# hostname to $MACHINE_ACCENT (hex) + $MACHINE_ACCENT_RGB (ANSI truecolor).
# That one accent drives the starship skull (below), the fzf/sesh border, and
# the tmux status bg (tmux.conf sources the same file). Change a machine's
# colour in that ONE file. Skull glyph: 󰯈. m1=blue, m4=green, omarchy=purple.
# ----------------------------------------------------------------------------
[ -r "$HOME/.config/machine-accent.sh" ] && source "$HOME/.config/machine-accent.sh"
export MACHINE_ACCENT MACHINE_ACCENT_RGB
export STARSHIP_MACHINE=$'\e[38;2;'"${MACHINE_ACCENT_RGB:-102;92;84}"$'m󰯈\e[0m'

# Lazy-load GPG agent (saves 50-100ms, only launches when GPG is used)
if (( $+commands[gpg] )); then
  gpg() {
    gpgconf --launch gpg-agent > /dev/null 2>&1
    unfunction gpg
    command gpg "$@"
  }
fi


if command -v sketchybar &>/dev/null; then
function brew() {
	command brew "$@"
	if [[ $* =~ "upgrade" ]] || [[ $* =~ "update" ]] || [[ $* =~ "outdated" ]] || [[ $* =~ "list" ]] || [[ $* =~ "install" ]] || [[ $* =~ "uninstall" ]] || [[ $* =~ "bundle" ]] || [[ $* =~ "doctor" ]] || [[ $* =~ "info" ]] || [[ $* =~ "cleanup" ]]; then
		sketchybar --trigger brew_update
	fi
}
fi

# Lazy-load gopass completion (saves 100-200ms on shell startup)
if (( $+commands[gopass] )); then
  gopass() {
    source <(command gopass completion zsh)
    unfunction gopass
    command gopass "$@"
  }
fi

# Navigation
# NOTE: call eza directly, not the `l` alias. Zsh expands aliases when it PARSES
# a function, and `l` is defined ~180 lines below — so `&& l` used to end every
# fcd with "command not found: l".
fcd() { cd "$(fd --type d | fzf)" && eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions; }
ff() { echo "$(find . -type f -not -path '*/.*' | fzf)" | pbcopy }
fv() { nvim "$(find . -type f -not -path '*/.*' | fzf)" }

### FZF ###
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'
source <(fzf --zsh)

# Per-machine border for FZF (applies to Sesh and other FZF interfaces).
# Colour follows $MACHINE_ACCENT from ~/.config/machine-accent.sh (green m1 / blue m4).
export FZF_DEFAULT_OPTS="--border=rounded --color=border:${MACHINE_ACCENT:-#00ff00}"

# Note: var names stay FZF_ALT_C_OPTS / FZF_CTRL_T_OPTS — each widget reads its
# own var regardless of which key triggers it, so the previews follow the
# widget to its remapped key (see the rebind block below).
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always --icons --level=3 {} | head -200'"   # fzf-cd-widget (eza tree)
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {}'"                  # fzf-file-widget (bat)
# Note: FZF sourced via `source <(fzf --zsh)` above - removed redundant sourcing

# fzf key remap. Must come after the `fzf --zsh` source above (which binds the
# defaults \ec/^T). Result:
#   Alt-F  -> fzf-file-widget  (insert file paths, bat preview)  [was Ctrl-T]
#   Ctrl-F -> fzf-cd-widget    (cd into dir, eza tree preview)    [was Alt-C]
#   Ctrl-T -> fzf-file-widget  (kept, default)
#   Alt-C  -> capitalize-word  (restored zsh default)
for _km in emacs vicmd viins; do
  bindkey -M "$_km" '\ec' capitalize-word   # Alt-C back to zsh default
  bindkey -M "$_km" '\ef' fzf-file-widget   # Alt-F -> file picker
  bindkey -M "$_km" '^f'  fzf-cd-widget     # Ctrl-F -> cd widget
done
unset _km

# Cache brew --prefix to avoid repeated calls (saves 100-200ms)
HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-$(brew --prefix)}"
source "$HOMEBREW_PREFIX/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo $'{}"         "$@" ;;
    ssh)          fzf --preview 'dig {}'                   "$@" ;;
    *)            fzf --preview "bat -n --color=always --line-range :500 {}" "$@" ;;
  esac
}

# Completion initialization with cache optimization (must be before UV/Starship/Zoxide)
# All extra completion dirs are folded in here so compinit runs exactly ONCE.
fpath=($HOME/.docker/completions ~/.zfunctions $fpath)
autoload -Uz compinit

# Rebuild the completion dump at most once per day; otherwise take compinit's
# fast path (-C skips the security audit and reuses the cached dump, ~100ms).
# NOTE: the old guard `[[ -n ...(#qNmh+24) ]]` never matched — glob qualifiers
# don't expand inside [[ ]], so the string was always non-empty and every shell
# hit the slow full-rebuild branch. Use an array glob (filename generation DOES
# run there): (Nmh-24) = exists AND modified within the last 24h → fresh.
_zdump_fresh=(${ZDOTDIR:-$HOME}/.zcompdump(Nmh-24))
if (( ${#_zdump_fresh} )); then
  compinit -C -i          # fresh dump → fast path
else
  compinit -i             # missing or >24h old → full rebuild
fi
unset _zdump_fresh

# Yazi — launcher named `y` (yazi convention). NOT `f`: the f key is a
# kanata home-row-mod tap-hold (tap=f / hold=Lctl), so launching via `f`
# leaks a stray `f` into yazi on startup → drops you into find mode.
# Same hazard for `s` (tap=s / hold=Lalt): a stray `s` tap opens yazi's
# `search:` box on startup. `yazi` is aliased to this wrapper (below) so the
# flush applies however you launch. `command yazi` avoids alias recursion.
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	# Drain buffered type-ahead so a leaked home-row-mod tap (s/f/…) doesn't
	# land in yazi as search/find on startup.
	while read -t 0 -k 1 -s 2>/dev/null; do :; done
	command yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
alias yazi='y'

# UV Python - lazy-load completions (saves ~15ms on shell startup)
if (( $+commands[uv] )); then
  _uv_completion_loaded=0
  uv() {
    if (( !_uv_completion_loaded )); then
      source <(command uv generate-shell-completion zsh)
      _uv_completion_loaded=1
    fi
    command uv "$@"
  }
fi

# Ctrl-F is now the fzf cd-widget (see fzf rebind block above)
bindkey '^u' up-line-or-search
bindkey '^p' down-line-or-search

# Starship prompt initialization with proper tmux integration
export STARSHIP_CONFIG=~/.config/starship/starship.toml

# Ensure proper prompt handling in tmux
if [ -n "$TMUX" ]; then
    export STARSHIP_SHELL="zsh"
fi

eval "$(starship init zsh)"

alias pass="gopass"

# Git
alias gc="git commit -m"
alias gca="git commit -a -m"
alias gp="git push origin HEAD"
alias gpu="git pull origin"
alias gs="git status"

# Kanata - restart to pick up Bluetooth keyboards after boot
alias kr='sudo launchctl kickstart -k system/com.example.kanata'

#Github
alias ghl="gh repo list"
alias glog="git log --graph --topo-order --pretty='%w(100,0,6)%C(yellow)%h%C(bold)%C(black)%d %C(cyan)%ar %C(green)%an%n%C(bold)%C(white)%s %N' --abbrev-commit"
alias gdiff="git diff"
alias gco="git checkout"
alias gb='git branch'
alias gba='git branch -a'
alias gadd='git add'
alias ga='git add -p'
alias gcoall='git checkout -- .'
alias gr='git remote'
alias gre='git reset'


# Claude Code: hide $TMUX so it doesn't downgrade itself to 256-color inside
# tmux (its hardcoded tmux-compat heuristic). Restores true 24-bit colors
# (e.g. the vivid mascot). Harmless outside tmux (env -u no-ops on unset vars).
alias claude='env -u TMUX -u TMUX_PANE claude'

# Docker
alias dock="open -a docker && while ! docker info > /dev/null 2>&1; do sleep 1 ; done"
alias dkill='killall "Docker Desktop" && sleep 1 && dock'
alias dco="docker compose"
alias dps="docker ps"
alias dpa="docker ps -a"
alias dl="docker ps -l -q"
alias dx="docker exec -it"

# Dirs
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
alias ......="cd ../../../../.."

# Nmap
alias nm="nmap -sC -sV -oN nmap"

# K8S
alias k="kubectl"
alias ka="kubectl apply -f"
alias kg="kubectl get"
alias kd="kubectl describe"
alias kdel="kubectl delete"
alias kgpo="kubectl get pod"
alias kgd="kubectl get deployments"
alias kc="kubectx"
alias kns="kubens"
alias kl="kubectl logs -f"
alias ke="kubectl exec -it"
alias kcns='kubectl config set-context --current --namespace'

# HTTP requests with xh!
alias http="xh"

# Eza
alias ls="eza -l --icons --git -a"
alias lt="eza --tree --level=2 --long --icons --git"
alias ltree="eza --tree --level=2  --icons --git"
alias l="eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions"
alias ll="eza --color=always --long --git --icons=always"

export EDITOR='nvim'
export VISUAL='nvim'

# NEOVIM
alias n='NVIM_APPNAME="nvim" nvim'
alias vim='nvim'

# NVIM config selecting
vv() {
  # Assumes all configs exist in directories named ~/.config/nvim-*
  local config=$(fd --max-depth 1 --glob 'nvim-*' ~/.config | fzf --prompt="Neovim Configs > " --height=~50% --layout=reverse --border --exit-0)
  [[ -z $config ]] && echo "No config selected" && return
  NVIM_APPNAME=$(basename $config) nvim $@
}

# VI Mode!!!
bindkey jk vi-cmd-mode

# Quality of life keymaps
alias cl='clear'
alias ta='tmux attach -d'

# Config
alias conf="cd $HOME/dotfiles && nvim"
alias confn="cd $HOME/.config/nvim && nvim"

# notes
alias notes="cd ~/vaults/CyperX && nvim 00-index.md"
alias vaults="cd ~/vaults && nvim"
# ======================
# SESH SESSION MANAGEMENT
# ======================

# Core aliases
alias sl='sesh list -t -c -d'                      # List sessions (compact, deduplicated)

sc() {
    # NOTE: do NOT add `exec </dev/tty` here — it poisons the shell's stdin and
    # makes `tmux attach` fail with "can't use /dev/tty" (and breaks bare tmux
    # afterward). fzf opens /dev/tty itself, so it isn't needed.
    local session="${1:-$(sesh list | fzf --height 40% --reverse --border)}"
    [[ -z "$session" ]] && return
    # No `TMUX=` prefix: let sesh switch-client when inside tmux, attach when out.
    sesh connect "$session"
}

# Management aliases
alias tki='tmux kill-session -t'              # Kill specific session
alias tkas='tmux kill-server'              # Kill all sessions

# Code Workspaces
alias C="cd ~/Code/"

# ----- Bat (better cat) -----
export BAT_THEME=tokyonight_night

# ---- Zoxide (better cd) ----
# Loaded eagerly (~10ms). It CANNOT be lazy-loaded: `zoxide init` is what installs
# the chpwd hook that RECORDS every directory you enter. Behind a lazy `z()` wrapper
# nothing is recorded until you happen to call `z` in that specific shell, so the
# database only ever learned about dirs you already reached through zoxide — it
# could never learn from a plain `cd`. Verified: $chpwd_functions held only
# _direnv_hook. 10ms is the price of the feature working at all.
eval "$(zoxide init zsh)"

# ============================================================================
# PATH CONFIGURATION (Consolidated)
# ============================================================================
# Order: Higher priority paths first
# Author: cyperx (https://github.com/cyperx84)

export GOPATH="$HOME/.local/go"

# High-priority paths (prepended)
export PATH="$HOME/.local/share/bob/nvim-bin:$PATH"       # Bob-managed Neovim
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"             # Homebrew Ruby
export PATH="/opt/homebrew/sbin:$PATH"                     # Homebrew system binaries
export PATH="$GOPATH/bin:$PATH"                            # Go binaries
export PATH="$HOME/.npm-global/bin:$PATH"                  # Global npm
export PATH="/opt/homebrew/opt/icu4c@77/bin:$PATH"         # ICU library
export PATH="/usr/local/bin:/usr/local/sbin:$PATH"

# Low-priority paths (appended)
export PATH="$PATH:$HOME/.lmstudio/bin"                    # LM Studio CLI

alias cc="claude --dangerously-skip-permissions"
alias ccmd="cmd --yolo"
# ======================
# AUDIO DEVICE SWITCHING
# ======================

# FZF-based output device selector
audio-output() {
    local device
    device=$(SwitchAudioSource -a -t output | fzf --prompt="Output > " --height=40% --reverse --border)
    [[ -n "$device" ]] && SwitchAudioSource -t output -s "$device" && echo "Output: $device"
}

# FZF-based input device selector
audio-input() {
    local device
    device=$(SwitchAudioSource -a -t input | fzf --prompt="Input > " --height=40% --reverse --border)
    [[ -n "$device" ]] && SwitchAudioSource -t input -s "$device" && echo "Input: $device"
}

# Quick aliases
alias ao='audio-output'
alias ai='audio-input'
alias as='echo "Output: $(SwitchAudioSource -c -t output)" && echo "Input: $(SwitchAudioSource -c -t input)"'

# Quick output device switches
alias speakers='SwitchAudioSource -t output -s "Mac mini Speakers"'
alias monitor='SwitchAudioSource -t output -s "LG ULTRAGEAR+"'
alias mod-out='SwitchAudioSource -t output -s "Mod"'
alias scarlett-out='SwitchAudioSource -t output -s "Scarlett 2i2 USB"'
alias blackhole-out='SwitchAudioSource -t output -s "BlackHole 16ch"'

# Quick input device switches
alias scarlett-in='SwitchAudioSource -t input -s "Scarlett 2i2 USB"'
alias mod-in='SwitchAudioSource -t input -s "Mod"'
alias blackhole-in='SwitchAudioSource -t input -s "BlackHole 16ch"'

# Recording mode (Multi-Output + BlackHole input for screen recording with system audio)
# alias rec='SwitchAudioSource -t output -s "Multi-Output Device" && SwitchAudioSource -t input -s "BlackHole 16ch" && echo "Recording mode ON"'
# alias rec-off='SwitchAudioSource -t output -s "Mac mini Speakers" && SwitchAudioSource -t input -s "Scarlett 2i2 USB" && echo "Recording mode OFF"'

# Lazy-load direnv (saves 50-100ms, handles initial directory)
if (( $+commands[direnv] )); then
  _direnv_lazy_load() {
    add-zsh-hook -d chpwd _direnv_lazy_load
    add-zsh-hook -d precmd _direnv_first_prompt
    eval "$(direnv hook zsh)"
    unfunction _direnv_lazy_load _direnv_first_prompt 2>/dev/null
    # direnv will prompt user to run 'direnv allow' if .envrc is blocked
  }
  _direnv_first_prompt() { _direnv_lazy_load; }
  autoload -U add-zsh-hook
  add-zsh-hook chpwd _direnv_lazy_load
  add-zsh-hook precmd _direnv_first_prompt  # Trigger on first prompt
fi

# OpenClaw Completion
[ -f "$HOME/.openclaw/completions/openclaw.zsh" ] && source "$HOME/.openclaw/completions/openclaw.zsh"
export PATH="$HOME/.local/bin:$PATH"

# Gemini CLI OAuth workaround (CodeAssist 400)
export GOOGLE_CLOUD_PROJECT="gemini-cli"
command -v gog &>/dev/null && eval "$(gog completion zsh)"
export PATH="$HOME/.openclaw/bin:$PATH"
export PATH="$HOME/bin:$PATH"

# grok (Grok Build CLI) — Homebrew cask `grok-build` owns the binary now.
# /opt/homebrew/bin/{grok,agent} + brew's own zsh completions are already on PATH/fpath.
# Do NOT re-add `$HOME/.grok/bin` here: grok's internal installer symlinks there and
# would silently shadow the brew binary. Update with: brew upgrade --cask grok-build

# Agents herdr does not know natively (it tracks claude/codex/etc itself).
# ~/.local/bin/herdr-run reports working/idle to `herdr pane report-agent`, so these
# show up in the navigator + SketchyBar agent cluster like a first-class agent.
# Signature is `herdr-run <label> <command...>` — the name looks doubled only because
# the label and the binary happen to share a name. Not a typo, do not "fix" it.
# Outside a herdr pane HERDR_PANE_ID is unset and it is a plain passthrough.
# Aliases do not recurse: zsh expands the first word only, and the real binary is
# resolved inside a bash script where these aliases do not exist.
alias reasonix="herdr-run reasonix reasonix"

# cmd and commandcode are the same tool, two entrypoints
alias cmd="herdr-run cmd cmd"
alias commandcode="herdr-run commandcode commandcode"

# opencode
export PATH=/Users/cyperx/.opencode/bin:$PATH
