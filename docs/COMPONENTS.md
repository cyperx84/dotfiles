# Dotfiles Components Reference

> **🧭 Navigation Hub**
> [Window Management](#window-management) • [Terminal Environment](#terminal-environment) • [Development Tools](#development-tools) • [Input Management](#input-management) • [System Integration](#system-integration)

## Overview

This document provides comprehensive documentation for all 15+ components in the dotfiles repository, organized by functional category with detailed configuration references and integration points.

**Repository Structure**: Each component follows GNU Stow conventions with configurations in `component/.config/tool/` format for automatic symlinking.

---

## Window Management

### 🚀 OmniWM - Tiling Window Manager
**Purpose**: macOS tiling window manager with native keybindings
**Status**: ✅ Active (PRIMARY)
**Dependencies**: Apple Silicon, macOS 26 or later; Accessibility and Input Monitoring permissions

**Key Files**:
- `omniwm/.config/omniwm/settings.luau` - Gaps, workspaces, layout defaults
- `omniwm/.config/omniwm/init.luau` - Shortcuts, app rules, SketchyBar hook
- `sketchybar/.config/sketchybar/plugins/wm.sh` - One interface over OmniWM and AeroSpace

**Configuration Highlights**:
```lua
-- settings.luau
general = { defaultLayoutType = "dwindle", ipcEnabled = true }, -- omniwmctl needs IPC
gaps = { size = 20, outer = { left = 20, right = 20, bottom = 20, top = 52 } }, -- top: SketchyBar
hotkeys = {}, -- clears OmniWM's default Option shortcuts

-- init.luau
bind("Control+Shift+H", cmd.focus("left"))
wm.rule({ bundleId = "com.hnc.Discord", assignToWorkspace = "4", assignToWorkspaceForAllWindows = true })
```

**Integration Points**:
- **SketchyBar**: `workspace.active` event runs `highlight_space.sh`; window counts refresh on a 5s poll
- **Hammerspoon and agent_jump**: Go through `wm.sh`, so they work with either window manager
- **Automatic**: Login item, reloads its config on save

**Settings window**: OmniWM's settings window writes to `settings.luau`, which is a symlink into this repo. Changes made there show up as uncommitted. Applying a welcome-screen preset overwrites the file.

**Key Features**:
- **Dwindle layout**: Each new window splits the space in half
- **Scrolling layout**: Full-width windows, one at a time (`shift+ctrl+a`, back with `shift+ctrl+t`)
- **Tab groups**: `cmd+alt+shift+hjkl` joins windows
- **Service Mode**: Advanced operations mode (`shift+alt+cmd+r`)
- **CLI**: `omniwmctl` command

**Service Management**:
```bash
open -a OmniWM                                # Start
pkill -x OmniWM; sleep 1; open -a OmniWM      # Restart
omniwmctl ping                                # Check it is responding
omniwmctl query workspaces --format table     # List workspaces
```

**Fallback**: AeroSpace (`aerospace/.config/aerospace/aerospace.toml`) has the same shortcuts and stays installed, but does not start at login. The two cannot run together. To switch back: `pkill -x OmniWM; open -a AeroSpace`

**Common Operations**: See [KEYBINDS.md - Window Management](KEYBINDS.md#window-management)

### 🔲 JankyBorders - Window Borders
**Purpose**: Lightweight window border system for visual clarity
**Status**: ✅ Active
**Dependencies**: None

**Key Files**:
- `borders/.config/borders/bordersrc` - Configuration script

**Configuration**:
```bash
options=(
    style=round
    width=5.0
    hidpi=on
    active_color=0xff00ff00    # Bright green for active window
    inactive_color=0xff494d64  # Muted gray for inactive windows
)
borders "${options[@]}"
```

**Integration Points**:
- **Auto-start**: Homebrew service (`brew services start borders`)
- **Visual**: Provides clear window boundaries

**Service Management**:
```bash
brew services start borders      # Start
brew services restart borders    # Restart
pgrep -l borders                 # Check if running
```

### 📊 SketchyBar - Menu Bar Replacement
**Purpose**: Customizable macOS menu bar with system information
**Status**: ✅ Active
**Dependencies**: OmniWM for workspace information, various system tools

**Key Files**:
- `sketchybar/.config/sketchybar/sketchybarrc` - Lua entry point and SbarLua bootstrap
- `sketchybar/.config/sketchybar/init.lua` - Main module loader
- `sketchybar/.config/sketchybar/items/` - 21 Lua item modules
- `sketchybar/.config/sketchybar/plugins/` - Shell runtime helpers
- `sketchybar/.config/sketchybar/helper/` - C system-metrics helper

**Architecture**:
```
sketchybar/
├── sketchybarrc          # Loads SbarLua and starts the event loop
├── init.lua              # Loads bar, defaults, bootstrap, and items
├── items/                # Declarative Lua item definitions
│   ├── spaces.lua        # Workspaces and event subscription
│   ├── agents.lua        # AI-agent status items
│   ├── cpu.lua           # C-helper-backed CPU graphs
│   └── ...               # Battery, network, volume, calendar, etc.
├── plugins/              # Shell helpers called by Lua items
│   ├── refresh_spaces.sh # Batched workspace refresh
│   ├── wm.sh             # Talks to OmniWM or AeroSpace
│   ├── agents_lib.sh     # Shared agent-status logic
│   ├── temperature.sh    # M4-aware thermal reading
│   └── ...               # Additional focused helpers
└── helper/               # Compiled system-metrics helper source
```

The old shell item definitions and unused plugins were removed after the SbarLua
migration. Lua owns item creation and event subscriptions; shell remains only
where a focused runtime helper is useful.

**Temperature Monitoring (M4 Mac)**:
The temperature plugin uses `smctemp` to read heatsink temperature (TH0x sensor) instead of die hotspot sensors. This provides meaningful temperature readings on M4 Macs where die sensors report 90°C+ even at idle.
- **Dependency**: `brew tap narugit/tap && brew install narugit/tap/smctemp`
- **Fallback**: Uses macmon if smctemp unavailable (less accurate on M4)
- **Cache**: `/tmp/sketchybar_temp_cache`

**Styling**:
- **Position**: Top bar, 35px height
- **Font**: MonaspiceKr Nerd Font
- **Theme**: Green/orange color scheme with blur effects
- **Interaction**: Click handlers for space switching

**Testing & Validation**:
- `~/.config/sketchybar/test_sketchybar.sh` - Plugin testing
- `~/.config/sketchybar/debug_sketchybar.sh` - Debugging tools
- `~/.config/sketchybar/plugin_health_monitor.sh` - Health monitoring

---

## Terminal Environment

### 👻 Ghostty - Terminal Emulator
**Purpose**: Modern GPU-accelerated terminal with extensive customization
**Status**: ✅ Active (Primary Terminal)
**Dependencies**: MonaspiceNe Nerd Font

**Key Files**:
- `ghostty/.config/ghostty/config` - Main configuration

**Core Configuration**:
```toml
# Font & Appearance
font-family = "MonaspiceNe Nerd Font"
font-size = 11
theme = "Monokai Remastered"

# macOS Integration
macos-titlebar-style = hidden
macos-option-as-alt = true
window-decoration = false

# Performance
renderer = opengl
```

**Visual Effects Library**:
```
shaders/
├── matrix-hallway.glsl    # Matrix digital rain
├── starfield.glsl         # Animated starfield
├── crt.glsl              # CRT monitor effect
├── galaxy.glsl           # Galaxy spiral
├── nordic-aurora.glsl    # Aurora borealis
└── ... (51+ more effects)
```

**Integration**:
- Works with Tmux for color passthrough
- Optimized for macOS with proper input handling

### 🪟 Tmux - Terminal Multiplexer
**Purpose**: Advanced terminal session management with plugin ecosystem
**Status**: ✅ Active
**Dependencies**: TPM (plugin manager), various utilities

**Key Files**:
- `tmux/.tmux.conf` - Main configuration (249 lines)
- Plugin configurations embedded

**Core Features**:
```bash
# Prefix key: Ctrl+A (not default Ctrl+B)
set-option -g prefix C-a

# Vi-style navigation
setw -g mode-keys vi
bind-key h select-pane -L
bind-key j select-pane -D
bind-key k select-pane -U
bind-key l select-pane -R
```

**Plugin Ecosystem** (10+ plugins):
- `tmux-plugins/tmux-yank` - System clipboard integration
- `christoomey/vim-tmux-navigator` - Neovim integration
- `tmux-plugins/tmux-resurrect` - Session persistence
- `sainnhe/tmux-fzf` - FZF integration
- `omerxx/tmux-floax` - Floating terminals
- `niksingh710/minimal-tmux-status` - Clean status bar
- `wfxr/tmux-fzf-url` - URL opening
- `joshmedeski/tmux-nerd-font-window-name` - Nerd font icons

**Session Management**:
- **Sesh Integration**: `C-a T` for advanced session switcher
- **Quick Operations**: `C-a N` (new), `C-a R` (rename), `C-a X` (kill)

**Integration Points**:
- **Neovim**: Seamless pane navigation via vim-tmux-navigator
- **Sesh**: Session management and templates
- **FZF**: Fuzzy finding for sessions and files
- **Ghostty**: Color and terminal capability passthrough

**Session Scripts**:
**Location**: `sesh/.config/sesh/scripts/`

**Structure**:
- `core/` - Core session logic (sesh_switcher.sh, sesh_list.sh, sesh_preview.sh, sesh_clean_selection.sh)
- `lib/` - Shared libraries (sesh_colors.sh, sesh_common.sh, sesh_icons.sh, sesh_preview_common.sh)
- `utils/` - Utility scripts (docker_session.sh, sesh_create_new.sh, sesh_edit.sh, sesh_kill.sh, sesh_session_helper.sh, sesh_smart_start.sh)

**Integration**:
- Called from tmux keybindings: `M-e` (Alt+e - session switcher via `core/sesh_switcher.sh`)
- Used by FZF session switcher for previews
- Referenced in `sesh.toml` for preview_command
- Provide enhanced display with icons and contextual information

### 🐚 Zsh - Z Shell
**Purpose**: Modern shell with extensive enhancements and aliases
**Status**: ✅ Active (Default Shell)
**Dependencies**: Homebrew packages for various tools

**Key Files**:
- `zsh/.zshrc` - Main configuration (361 lines)

**Enhancement Categories**:

**Terminal Integration**:
```bash
# Ghostty + Tmux detection
if [ -n "$TMUX" ]; then
    export TERM="tmux-256color"
elif [ "$TERM_PROGRAM" = "ghostty" ]; then
    export TERM="xterm-ghostty"
fi
```

**FZF Integration**:
```bash
# Enhanced preview and completion
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always --icons --level=3 {} | head -200'"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {}'"

# Custom functions
fcd() { cd "$(find . -type d -not -path '*/.*' | fzf)" && l; }
fv() { nvim "$(find . -type f -not -path '*/.*' | fzf)" }
```

**Alias Categories** (70+ aliases):
- **Git**: `gc`, `gp`, `gs`, `glog`, etc. ([full list](KEYBINDS.md#git-workflow))
- **Docker**: `dock`, `dco`, `dps`, `dx`, etc.
- **Kubernetes**: `k`, `kg`, `kd`, `kl`, etc.
- **Navigation**: `..`, `...`, `C` (Code), `conf` (dotfiles)
- **File Operations**: `ls` (eza), `lt` (tree), `l` (clean listing)

**Plugin Integration**:
- `zsh-fast-syntax-highlighting` - Real-time syntax highlighting
- `zsh-autosuggestions` - Intelligent completions
- `fzf-tab` - FZF-powered tab completion

### 🌟 Starship - Cross-Shell Prompt
**Purpose**: Highly customizable shell prompt with multiple themes
**Status**: ✅ Active
**Dependencies**: Nerd fonts for icons

**Key Files**:
- `starship/.config/starship/starship.toml` - Active configuration
- `starship/.config/starship/starship-*.toml` - 5 theme variants

**Available Themes** (5 total):
```
starship/
├── starship.toml                    # Default (Gruvbox Dark Neon)
├── starship-gruvbox-rainbow.toml    # Colorful variant
├── starship-jetpack.toml           # Minimal modern
├── starship-gruvbox-dark-neon.toml # High contrast
└── starship-tokyo-night.toml       # Tokyo Night variant
```

**Theme Switching**:
```bash
# In zsh/.zshrc, change the export line:
export STARSHIP_CONFIG=~/.config/starship/starship-gruvbox-rainbow.toml
```

**Features**:
- Git integration with branch/status indicators
- Language detection (Python, Node, Rust, etc.)
- Performance metrics and timing
- Tmux-aware prompt handling

---

## Development Tools

### 🎨 Neovim - Text Editor
**Purpose**: Comprehensive development environment based on kickstart.nvim
**Status**: ✅ Active
**Dependencies**: LSP servers, various CLI tools

**Key Files**:
- `nvim/.config/nvim/init.lua` - Entry point
- `nvim/.config/nvim/lua/keymaps.lua` - Core keybindings ([detailed guide](NEOVIM_KEYBINDS.md))
- `nvim/.config/nvim/lua/custom/plugins/` - 37 plugin configurations

**Core Architecture** (separate repo at `~/.config/nvim`):
```
nvim/
├── init.lua                    # Main entry point
├── lua/
│   ├── keymaps.lua            # Core keybindings
│   ├── options.lua            # Editor settings
│   ├── autocmds.lua           # Auto commands
│   ├── lazy-plugins.lua       # Plugin management
│   └── custom/plugins/        # Plugin configurations
│       ├── telescope.lua      # Fuzzy finding
│       ├── lspconfig.lua      # Language servers
│       ├── codecompanion.lua  # AI assistance
│       ├── obsidian.lua       # Note-taking
│       └── ... (25+ more)
```

**Key Plugin Categories**:
- **Language Support**: LSP, completion, debugging
- **File Management**: Telescope, mini.files, oil, yazi
- **Git Integration**: Neogit, fugitive, gitsigns
- **AI Assistance**: CodeCompanion, Claude integration
- **Note-taking**: Obsidian integration with 15+ commands

**Integration Points**:
- **Tmux**: `vim-tmux-navigator` for seamless pane navigation
- **System Clipboard**: `<leader>y` bindings
- **File Managers**: Multiple options (telescope, oil, yazi, mini.files)
- **Git Workflows**: Terminal aliases + Neovim GUI operations

### 🌊 Sesh - Session Management
**Purpose**: Modern session management with fuzzy finding and templates
**Status**: ✅ Active
**Dependencies**: Tmux, FZF

**Key Files**:
- `sesh/.config/sesh/sesh.toml` - Session definitions
- `sesh/.config/sesh/scripts/` - Session management scripts

**Session Templates**:
```toml
[[session]]
name = "⚙️ Dotfiles"
path = "~/dotfiles"
startup_command = "nvim"

[[session]]
name = "💻 Claude Dev"
path = "~/.local/share/nvim/lazy/claudecode.nvim"
startup_script = "~/.config/sesh/scripts/claude_dev.sh"
```

**Enhanced Workflow**:
- **Quick Access**: `sd` (fuzzy connect), `sl` (list), `sc` (connect)
- **Status Monitoring**: `sesh-dashboard`, `sesh-current`, `sesh-info`
- **Integration**: Works with tmux for complete session management

**Validation**: Manual validation via `sesh list` (validation script removed Oct 2025)

---

## Input Management

### 🥋 Kanata - Advanced Keyboard Remapper (Active)
**Purpose**: Sophisticated keyboard remapping with home row modifiers
**Status**: ✅ Active (PRIMARY)
**Dependencies**: Karabiner-DriverKit-VirtualHIDDevice (for input interception)

**Key Files**:
- `kanata/.config/kanata/kanata.kbd` - Layer definitions
- `/Library/LaunchDaemons/com.example.kanata.plist` - Auto-start daemon

**Binary Path**: `/opt/homebrew/bin/kanata` (Homebrew symlink)

**Homebrew Symlink Strategy**: The LaunchDaemon references the stable Homebrew symlink at `/opt/homebrew/bin/kanata` rather than the versioned Cellar path, so the plist keeps resolving the current binary after an upgrade instead of pointing at a deleted Cellar path. That is *all* the symlink buys you. **It does NOT make TCC permissions survive `brew upgrade`.** macOS TCC (Transparency, Consent, and Control) keys grants to the binary's code-signature hash (cdhash), not its path — so a new kanata version is a new hash, which invalidates **both** the Input Monitoring **and** Accessibility grants regardless of the stable symlink path. Both must be re-granted after any `brew upgrade kanata`, and kanata surfaces them **one at a time**. See MAINTENANCE.md → "Kanata Stops Working After `brew upgrade`".

**LaunchDaemon Details**:
- Uses a bash wrapper script with a **5-second startup delay** to allow the Karabiner DriverKit VirtualHID daemons to initialize first
- **KeepAlive**: `true` (unconditional restart on crash or exit)

**Active Remappings**:
- **Caps Lock**: Escape on tap, Ctrl on hold
- **Home Row Mods**: a/s/d/f → Cmd/Alt/Shift/Ctrl, j/k/l/; → Ctrl/Shift/Alt/Cmd
- **Right Shift**: Backspace
- **Tab**: Tab on tap, Hyper (Cmd+Alt+Shift+Ctrl) on hold
- **Apostrophe (')**: ' on tap, Numbers layer on hold
- **Forward slash (/)**: Regular / key (no layer)
- **Right Cmd**: Toggle home row mods on/off (tap to switch base↔vanilla layers)
- **Timing**: 200ms tap, 230ms hold thresholds

**Service Management**:
```bash
sudo launchctl print system/com.example.kanata   # Check status
sudo launchctl kickstart -k system/com.example.kanata  # Restart
ps aux | grep kanata | grep -v grep              # Verify running binary path
```

### ⌨️ Karabiner-Elements - Keyboard Remapping (Unconfigured)
**Purpose**: Alternative keyboard modifier (currently unused)
**Status**: ⚠️ Installed but unconfigured
**Dependencies**: None

**Key Files**:
- `karabiner/.config/karabiner/karabiner.json` - Configuration

**Current State**: `simple_modifications` is empty - no active remappings.
Kanata is the primary keyboard remapper.

---

## System Integration

### 🔧 Development Workflow Integration

**File Validation Scripts**:
- `sesh list` - Sesh session validation (manual)
- `~/.config/sketchybar/test_sketchybar.sh` - SketchyBar plugin testing
- `~/.config/sketchybar/debug_sketchybar.sh` - SketchyBar debugging

**BrewIntegration** (in `zsh/.zshrc:45-53`):
```bash
function brew() {
    command brew "$@"
    if [[ $* =~ "upgrade|update|install|uninstall" ]]; then
        sketchybar --trigger brew_update
    fi
}
```

**Cross-Tool Integration Points**:

1. **Window Management**: OmniWM ↔ JankyBorders ↔ SketchyBar
2. **Terminal Stack**: Ghostty ↔ Tmux ↔ Zsh ↔ Starship
3. **Session Management**: Sesh ↔ Tmux ↔ FZF
4. **Development**: Neovim ↔ Tmux ↔ Git ↔ File Managers
5. **Input**: Karabiner/Kanata ↔ All Applications

**Stow Management**:
All components use GNU Stow for deployment:
```bash
# Deploy macOS components
cd ~/dotfiles/mac
stow zsh tmux ghostty omniwm aerospace borders sketchybar kanata karabiner sesh starship hammerspoon

# Deploy individual components
stow ghostty omniwm sketchybar # etc.

# Remove components
stow -D component_name
```

---

## Component Status Overview

| Component | Status | Dependencies | Integration Level |
|-----------|--------|--------------|------------------|
| **OmniWM** | ✅ Active | None | Core (Window Management) |
| **AeroSpace** | 💤 Fallback | None | Installed, not started at login |
| **JankyBorders** | ✅ Active | None | Medium (Visual Enhancement) |
| **SketchyBar** | ✅ Active | OmniWM, System Tools | High (System Info) |
| **Ghostty** | ✅ Active | Fonts | Core (Terminal) |
| **Tmux** | ✅ Active | Plugins | High (Session Management) |
| **Zsh** | ✅ Active | Many CLI Tools | High (Shell Environment) |
| **Starship** | ✅ Active | Nerd Fonts | Medium (Prompt) |
| **Neovim** | ✅ Active | LSP Servers | High (Development) |
| **Sesh** | ✅ Active | Tmux, FZF | High (Session Management) |
| **Kanata** | ✅ Active | Karabiner-DriverKit | High (Input Remapping) |
| **Karabiner** | ⚠️ Unconfigured | None | Installed but unused |

---

## Related Documentation

- **[Keybinds Reference](KEYBINDS.md)** - Complete keybindings across all tools
- **[Neovim Keybinds](NEOVIM_KEYBINDS.md)** - Detailed Neovim mappings
- **[Workflow Guides](WORKFLOW_GUIDES.md)** - Cross-tool integration workflows
- **[Multi-LLM Workflow](MULTI_LLM_WORKFLOW.md)** - Claude Code + CodeCompanion orchestration
- **[Maintenance Guide](MAINTENANCE.md)** - Validation and troubleshooting
- **[Main Repository](../README.md)** - Installation and overview
- **[Agent Documentation](../AGENTS.md)** - Agent guidance

---

*This documentation provides complete coverage of all 15+ components in the dotfiles repository with cross-references and integration details for both human users and AI agents.*

---

## Author

**cyperx** - [GitHub Profile](https://github.com/cyperx84)

For issues or contributions, visit the [dotfiles repository](https://github.com/cyperx84/dotfiles).
