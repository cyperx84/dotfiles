---
id: README
tags: []
---

# 👾 cyperx's Dotfiles

```
          ▄████▄  ▓██   ██▓ ██▓███  ▓█████  ██▀███  ▒██   ██▒
         ▒██▀ ▀█   ▒██  ██▒▓██░  ██▒▓█   ▀ ▓██ ▒ ██▒▒▒ █ █ ▒░
         ▒▓█    ▄   ▒██ ██░▓██░ ██▓▒▒███   ▓██ ░▄█ ▒░░  █   ░
         ▒▓▓▄ ▄██▒  ░ ▐██▓░▒██▄█▓▒ ▒▒▓█  ▄ ▒██▀▀█▄   ░ █ █ ▒ 
         ▒ ▓███▀ ░  ░ ██▒▓░▒██▒ ░  ░░▒████▒░██▓ ▒██▒▒██▒ ▒██▒
         ░ ░▒ ▒  ░   ██▒▒▒ ▒▓▒░ ░  ░░░ ▒░ ░░ ▒▓ ░▒▓░▒▒ ░ ░▓ ░
           ░  ▒    ▓██ ░▒░ ░▒ ░      ░ ░  ░  ░▒ ░ ▒░░░   ░▒ ░
         ░         ▒ ▒ ░░  ░░          ░     ░░   ░  ░    ░  
         ░ ░       ░ ░                 ░  ░   ░      ░    ░  
         ░         ░ ░                                       
```

A curated collection of configuration files for a complete development environment, with macOS configs in `mac/` and Omarchy configs in `omarchy/`. This setup creates a beautiful, efficient, and highly customized workflow centered around tiling window management, terminal productivity, and modern development tools.

## 📚 Documentation Hub

> **🚀 Quick Start**: [Installation](#-installation) • **🔧 Components**: [Detailed Guide](docs/COMPONENTS.md) • **⌨️ Keybinds**: [Reference](docs/KEYBINDS.md) • **🔄 Workflows**: [Integration Guide](docs/WORKFLOW_GUIDES.md)

| Document | Purpose | For |
|----------|---------|-----|
| **[📋 Components Guide](docs/COMPONENTS.md)** | Detailed documentation for all 15+ tools | Understanding each component |
| **[⌨️ Keybinds Reference](docs/KEYBINDS.md)** | Complete keybindings across all tools | Quick reference and lookup |
| **[📝 Neovim Keybinds](docs/NEOVIM_KEYBINDS.md)** | Comprehensive Neovim mappings | Editor workflow mastery |
| **[🔄 Workflow Guides](docs/WORKFLOW_GUIDES.md)** | Cross-tool integration patterns | Learning tool combinations |
| **[🧠 Local MLX Gemma 4](docs/MLX_GEMMA_SETUP.md)** | Local Gemma 4 on MLX + MTP optimization | Running a fast local agent model |
| **[🔧 Maintenance Guide](docs/MAINTENANCE.md)** | Validation, troubleshooting, updates | System reliability |
| **[🤖 Agent Documentation](AGENTS.md)** | Agent guidance & guidelines | AI-assisted development |

## 🌟 Features

- **🪟 Tiling Window Management**: OmniWM tiling window manager
- **🔲 Window Borders**: JankyBorders for visual window separation
- **🎨 Beautiful Terminal**: Ghostty with custom shaders and Starship prompt
- **⌨️ Advanced Key Remapping**: Kanata with home row mods + Karabiner-Elements
- **📊 System Monitoring**: SketchyBar for elegant macOS menu bar replacement
- **🚀 Terminal Multiplexing**: Tmux with Catppuccin theme and advanced plugins
- **⚡ Modern Shell**: Zsh with FZF, syntax highlighting, and intelligent completions
- **🛠️ Development Ready**: Neovim with extensive plugin ecosystem

## 📂 Project Structure

```
dotfiles/
├── mac/                 # macOS configs — stow from here (target: ~)
│   ├── aerospace/       # AeroSpace, the fallback window manager
│   ├── borders/         # JankyBorders window border configuration
│   ├── ghostty/         # Modern terminal emulator configuration
│   ├── hammerspoon/     # Focus-follows-mouse automation
│   ├── herdr/           # AI-agent terminal multiplexer (alt tmux-style config)
│   ├── kanata/          # Advanced keyboard remapper with home row mods
│   ├── karabiner/       # Keyboard remapping and shortcuts
│   ├── macos/           # Brewfile + setup.sh provisioning
│   ├── omniwm/          # OmniWM tiling window manager
│   ├── scripts/         # Helper + validation scripts
│   ├── sketchybar/      # macOS menu bar replacement
│   ├── starship/        # Cross-shell prompt themes
│   ├── tmux/            # Terminal multiplexer configuration
│   ├── zsh/             # Z shell configuration and plugins
│   └── bootstrap.sh     # macOS provisioning entry point
├── omarchy/             # Omarchy configs — stow from here (target: $HOME)
│   ├── kanata/          # Home row mods + layers (port of mac kanata, user service)
│   └── scripts/         # install-kanata.sh
├── shared/              # Packages both platforms stow (ghostty shaders, yazi keymap)
└── docs/                # Shared documentation
```

> **Note:** Neovim configuration is a **separate repository** at [`github.com/cyperx84/nvim`](https://github.com/cyperx84/nvim) — clone directly to `~/.config/nvim`

## 🛠️ Components Overview

### 👻 **Ghostty** - Terminal Emulator
Modern GPU-accelerated terminal with extensive customization:
- **Font**: MonaspiceNe Nerd Font family with ligatures
- **Theme**: Monokai Remastered with transparency and blur effects
- **Features**: GPU-accelerated rendering with blur effects
- **Shortcuts**: Global quick terminal toggle (`cmd+/`)

**Key Features:**
- Font ligatures and stylistic sets (ss01-ss04, liga)
- Background blur and transparency effects
- macOS-specific optimizations
- Secure input handling

### 🦾 **Kanata** - Advanced Keyboard Remapper (Active)
Sophisticated keyboard remapping with home row modifiers:
- **Caps Lock**: Escape on tap, Ctrl on hold
- **Home Row Mods**: Hold a/s/d/f/j/k/l/; for modifiers (Cmd/Alt/Shift/Ctrl)
- **Right Shift**: Backspace
- **Tab**: Hyper key (Cmd+Alt+Shift+Ctrl) on hold
- **Apostrophe (')**: ' on tap, Numbers layer on hold
- **Forward slash (/)**: Regular / key (no layer)
- **Right Cmd**: Toggle home row mods on/off (tap to switch base↔vanilla layers)
- **Timing**: 200ms tap, 230ms hold thresholds
- **Binary**: `/opt/homebrew/bin/kanata` (Homebrew symlink)
- **Auto-start**: LaunchDaemon with 5s startup delay via bash wrapper
- **TCC Permissions**: Uses Homebrew symlink so permissions survive `brew upgrade`
- **Status**: ✅ Active (PRIMARY)

### ⛓️‍💥 **Karabiner-Elements** - Keyboard Remapping (Unconfigured)
Installed but currently unused:
- **Status**: ⚠️ `simple_modifications` is empty
- Kanata is the primary keyboard remapper

### 🚀 **OmniWM** - Tiling Window Manager (PRIMARY)
macOS tiling window manager configured in Luau:
- **Configuration**: `~/.config/omniwm/settings.luau` (gaps, workspaces) and `init.luau` (shortcuts, app rules)
- **Auto-start**: Login item, reloads its config on save
- **SketchyBar Integration**: A workspace event moves the highlight at once
- **Padding**: 52px top padding for SketchyBar, 20px inner gaps
- **Requires**: Apple Silicon, macOS 26 or later

**Key Features:**
- Dwindle tiling, plus a full-width scrolling layout
- Workspace navigation: `cmd+j/k/l` for workspaces 1-3
- Window focus: `shift+ctrl+hjkl`
- Window movement: `shift+ctrl+alt+hjkl`
- Toggle fullscreen: `shift+ctrl+w`
- Service mode: `shift+alt+cmd+r` for advanced operations

**Fallback:** AeroSpace stays installed with the same shortcuts but does not start at login. The two cannot run together. To switch back: `pkill -x OmniWM; open -a AeroSpace`

### 🔲 **JankyBorders** - Window Borders
Lightweight window border system for visual clarity:
- **Active Window**: Bright green border (`0xff00ff00`)
- **Inactive Windows**: Muted gray border (`0xff494d64`)
- **Style**: Rounded corners, 5px width
- **Config**: `~/.config/borders/bordersrc`
- **Auto-start**: `brew services start borders`

### 📊 **SketchyBar** - Menu Bar Replacement
Elegant and customizable macOS menu bar:
- **Appearance**: Top position, 40px height, blur effects
- **Font**: MonaspiceRn Nerd Font
- **Modules**: Spaces, front app, clock, volume, battery
- **Integration**: OmniWM workspace indicators with instant updates

### 🪟 **Tmux** - Terminal Multiplexer
Feature-rich terminal session management:
- **Prefix**: `Ctrl+A` (instead of default Ctrl+B)
- **Theme**: Catppuccin Mocha with custom status line
- **Navigation**: Vim-style pane navigation (`hjkl`)
- **Plugins**: 10+ plugins for enhanced functionality

**Key Plugins:**
- `tmux-sessionx` - Smart session management
- `tmux-floax` - Floating terminal windows
- `vim-tmux-navigator` - Seamless Vim integration
- `tmux-resurrect` + `tmux-continuum` - Session persistence

### 🚀 **Starship** - Cross-Shell Prompt
Highly customizable prompt with multiple themes:
- **Active Theme**: Gruvbox Dark Neon
- **Available Themes**: 5 different configurations
- **Features**: Git integration, language detection, performance metrics
- **Style**: Powerline-inspired with custom symbols

### 🦪 **Zsh** - Z Shell
Modern shell with extensive enhancements:
- **Syntax Highlighting**: Fast syntax highlighting
- **Autosuggestions**: Intelligent command completion
- **FZF Integration**: Fuzzy finding for files, commands, and history
- **Aliases**: 50+ productivity aliases for Git, Docker, K8s

**Key Features:**
- Custom FZF functions for navigation (`fcd`, `fv`, `f`)
- Yazi file manager integration
- UV Python environment management
- Extensive Git, Docker, and Kubernetes aliases

### 👾 **Neovim** - Text Editor
A powerful, modern Neovim setup based on kickstart.nvim with extensive customization.
**Separate repository** at [`github.com/cyperx84/nvim`](https://github.com/cyperx84/nvim) — clone to `~/.config/nvim`.

**Quick Facts:**
- **37 Plugin** configuration files
- **100+ Keybindings** organized by function
- **4 LSP Servers** configured (C/C++, Python, Rust, Lua)
- **4 AI Integrations** (Claude, CodeCompanion, Copilot, SuperMaven)
- **40+ Treesitter Languages** for syntax highlighting

**Key Features:**
- AI-assisted development with Claude Code and CodeCompanion
- Obsidian integration for knowledge management
- Advanced git workflow (Neogit, Gitsigns)
- DAP debugging with UI
- Multiple file explorers (Mini.files, Oil, Yazi)
- Tokyo Night theme with transparency

**Complete Documentation:** See [nvim repository](https://github.com/cyperx84/nvim) for full details, keybindings, and setup instructions.

## 🔧 Installation

### Prerequisites

First, ensure you have Homebrew installed:
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Essential Dependencies

#### Core Applications (Casks)
```bash
# Terminal & Input
brew install --cask ghostty                 # Modern GPU-accelerated terminal
brew install --cask karabiner-elements      # Advanced keyboard remapping

# Fonts
brew install --cask font-monaspice-nerd-font      # MonaspiceKr/Rn Nerd Font (sketchybar)
brew install --cask font-zed-mono-nerd-font      # ZedMono NFM (Ghostty regular)
brew install --cask font-monaspace                # Monaspace Radon/Krypton (Ghostty bold/italic)
brew install --cask font-sketchybar-app-font      # sketchybar app icons
```

#### System & Window Management
```bash
brew install --cask omniwm                     # OmniWM tiling window manager
brew install --cask nikitabobko/tap/aerospace  # AeroSpace, the fallback (optional)
brew tap FelixKratz/formulae && brew install borders  # JankyBorders window borders
brew install sketchybar                     # Menu bar replacement
brew install stow                           # Configuration management
```

#### Shell & Terminal Enhancement
```bash
brew install starship                       # Cross-shell prompt
brew install tmux                           # Terminal multiplexer
brew install zsh-fast-syntax-highlighting  # Shell syntax highlighting
brew install zsh-autosuggestions           # Shell autosuggestions
brew install fzf                           # Fuzzy finder
brew install fd                            # Modern 'find' replacement
brew install bat                           # Modern 'cat' with syntax highlighting
brew install eza                           # Modern 'ls' replacement
brew install zoxide                        # Smart directory jumper
brew install ripgrep                       # Fast text search
```

#### Development Tools
```bash
brew install nvim                          # Neovim text editor
brew install git                           # Version control
brew install gh                            # GitHub CLI
brew install yazi                          # Terminal file manager
brew install sesh                          # Session management
```

#### System Utilities
```bash
brew install jq                            # JSON processor
brew install wget                          # File downloader
brew install curl                          # Data transfer tool

# Temperature monitoring (required for M4 Macs)
brew tap narugit/tap && brew install narugit/tap/smctemp
```

#### Optional Tools
```bash
# Programming Languages
brew install uv                            # Python package manager
brew install node                          # Node.js runtime
brew install python                        # Python interpreter

# Kubernetes (if needed)
brew install kubectl                       # Kubernetes CLI
brew install kubectx                       # Kubernetes context switcher
brew install kubens                        # Kubernetes namespace switcher

# Additional Utilities
brew install docker                        # Containerization
brew install switchaudio-osx              # Audio source switcher
```

#### Quick Install Script
For convenience, you can install all essential dependencies at once:
```bash
# Essential packages only
brew install --cask ghostty karabiner-elements font-monaspice-nerd-font font-zed-mono-nerd-font font-monaspace font-sketchybar-app-font omniwm
brew tap FelixKratz/formulae && brew install borders
brew tap narugit/tap && brew install narugit/tap/smctemp  # M4 temperature monitoring
brew install sketchybar stow starship tmux herdr zsh-fast-syntax-highlighting zsh-autosuggestions fzf fd bat eza zoxide ripgrep nvim git gh yazi sesh jq wget curl

# Optional additions
brew install uv node python kubectl kubectx kubens docker switchaudio-osx kanata
```

### Setup Instructions

1. **Clone the repository:**
   ```bash
   git clone https://github.com/cyperx84/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

2. **Run the bootstrap script** (recommended — installs Homebrew, all Brewfile
   apps/casks/fonts, stows every config, sets up TPM and the Kanata daemon):
   ```bash
   ~/dotfiles/mac/bootstrap.sh
   ```

   Or stow manually from the platform subdirectory if you only want the symlinks:
   ```bash
   cd ~/dotfiles/mac
   stow zsh tmux omniwm aerospace borders sketchybar kanata karabiner sesh starship hammerspoon
   stow --no-folding ghostty               # shares ~/.config/ghostty with shared/ghostty
   stow --dir=../shared ghostty yazi       # packages shared with Omarchy
   ```

3. **Start services:**
   ```bash
   # Start OmniWM after stowing, so it finds the config.
   # Close its welcome screen without applying a preset, which would overwrite the config.
   open -a OmniWM

   # Start JankyBorders
   brew services start borders

   # Start SketchyBar
   brew services start sketchybar

   # Restart shell to load Zsh config
   exec zsh

   # Install Neovim plugins (on first launch)
   nvim  # Wait for plugins to download (~30-60 seconds)
   ```

4. **Manual macOS steps** (cannot be scripted — Apple security / TCC):

   These are the pieces `bootstrap.sh` *can't* do for you on a fresh machine:

   - **Karabiner DriverKit VirtualHIDDevice** — Kanata's keyboard remapping
     **will not work without it**, and it is *not* a Homebrew cask. Install the
     pinned driver (Kanata 1.11 is incompatible with DriverKit v7 — use **6.6.0**):
     ```bash
     # Download + install the v6.6.0 .pkg from the Karabiner releases:
     #   https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice/releases
     # then activate it:
     sudo /Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager activate
     ```
   - **Input Monitoring** — grant it to `kanata` and **OmniWM** in System Settings → Privacy &
     Security → Input Monitoring (remaps and window shortcuts stay dead until you do).
   - **Accessibility** — grant it to **OmniWM** and **Hammerspoon** in
     System Settings → Privacy & Security → Accessibility.
   - **Start at login** — turn it on in OmniWM's settings.
   - **Ghostty** — set as the default terminal if desired.

   > See the `provision-mac-twin` skill for the full fresh-Mac walkthrough,
   > including the Homebrew 6.x / Kanata / TCC gotchas.

## 🐧 Omarchy (fresh machine)

The `omarchy/` layer is a baseline on top of stock [Omarchy](https://omarchy.org/):
it only ships what differs from Omarchy's defaults, and installs through Omarchy's
own commands (`omarchy-pkg-add`, `omarchy install ...`, `omarchy bar ...`).

```bash
git clone https://github.com/cyperx84/dotfiles.git ~/dotfiles
~/dotfiles/omarchy/install.sh
```

Every installer is idempotent, so `install.sh` (or any single
`omarchy/scripts/install-<x>.sh`) is also how to re-apply after a change. Log out
and back in afterwards for kanata's input groups.

| Script | What it sets up |
|--------|-----------------|
| `install-git.sh`, `install-ssh.sh` | git config (gh credential helper), `~/.ssh/config` (hosts in untracked `config.local`) |
| `install-mise.sh` | Coding harnesses + runtimes pinned in `mise/.config/mise/config.toml` |
| `install-configs.sh` | bash, starship, ghostty (as the default terminal) |
| `install-hypr.sh` | Hyprland bindings and look'n'feel |
| `install-look.sh` | tokyo-night accent override, Ghostty cursor on the accent, bar transparency and clock |
| `install-herdr.sh`, `install-nvim.sh`, `install-yazi.sh` | Herdr (+ plugins, skill hook), Neovim configs, Yazi |
| `install-voxtype.sh` | Dictation (parakeet), driven by Ctrl+Space |
| `install-apps.sh` | Godot, Blender, grok-bot, Chrome (default) + Zen, Tailscale, ChatGPT, T3 Code |
| `install-t2-mac.sh` | T2 MacBook extras (audio profiles, supergfxctl); skips other machines |
| `install-kanata.sh` | Kanata user service + bar widget |

### Adding to the baseline

- **A CLI or coding harness:** `mise use -g <tool>`, then commit. It writes
  straight into the stowed `config.toml`. (Omarchy's own harness wrappers, e.g.
  `opencode` or `gemini`, do the same on first run.)
- **A desktop app:** add it to `install-apps.sh`. Plain packages go on the
  `omarchy-pkg-add` line; apps with an `omarchy install ...` installer get an
  `omarchy_install <package> <args>` line so Omarchy sets them up.
- **A config:** put it at `omarchy/<tool>/<path under $HOME>` and call
  `stow_package <tool>` (from `scripts/lib.sh`) in that tool's installer, which
  moves Omarchy's copy aside to `.bak` first. Use `--no-folding` when the app also
  writes its own files into that directory. A config both platforms use goes in
  `shared/<tool>/` instead, stowed with `stow_shared_package <tool>` here and the
  `SHARED_PACKAGES` list in `mac/bootstrap.sh`.
- **A theme colour or template:** an overlay goes in
  `omarchy/theme/.config/omarchy/themes/<theme>/`, a template (`{{ accent }}` and
  the rest of `colors.toml`) in `omarchy/theme/.config/omarchy/themed/` under a
  name of its own, so Omarchy's built-in templates stay untouched.
  `install-look.sh` links these absolute rather than stowing them (Omarchy copies
  theme folders without following links) and removes links whose file is gone.
- **A bar change:** an `omarchy bar ...` line in `install-look.sh`, never a stowed
  `shell.json` (the bar rewrites that file and would drop the symlink).
- **Never** run `omarchy refresh` on a stowed config (it replaces the symlink;
  re-run its installer to fix), and never edit `/usr/share/omarchy/`.

## 📦 Neovim Configuration

Neovim is a **standalone repository** at [`github.com/cyperx84/nvim`](https://github.com/cyperx84/nvim) — it is not a submodule of this dotfiles repo.

### Installation

```bash
# Clone the nvim configuration directly
git clone https://github.com/cyperx84/nvim.git ~/.config/nvim

# Launch Neovim (plugins auto-install on first run)
nvim
```

### Making Changes

```bash
# Make changes directly in the nvim repo
cd ~/.config/nvim
git add . && git commit -m "Your change"
git push
```

No submodule pointer updates needed — the repos are independent.

## ⚙️ Customization

### Keyboard Remapping
Kanata is the active keyboard remapper with home row mods:

**Kanata (Active):**
- **Binary**: `/opt/homebrew/bin/kanata` (Homebrew symlink, TCC permissions survive `brew upgrade`)
- **LaunchDaemon**: Uses bash wrapper with 5s startup delay to ensure Karabiner VirtualHID is ready

```bash
# Check status
sudo launchctl print system/com.example.kanata

# Restart after config changes
sudo launchctl kickstart -k system/com.example.kanata

# View config
cat ~/.config/kanata/kanata.kbd

# Verify binary path
ls -la /opt/homebrew/bin/kanata
```

**To switch to Karabiner-Elements:**
```bash
# Disable Kanata
sudo launchctl bootout system /Library/LaunchDaemons/com.example.kanata.plist

# Configure Karabiner-Elements via its GUI
# Add remappings to simple_modifications
```

### Starship Themes
Switch between different prompt themes by modifying `~/.zshrc`:
```bash
export STARSHIP_CONFIG=~/.config/starship/starship-gruvbox-dark-neon.toml
# export STARSHIP_CONFIG=~/.config/starship/starship-gruvbox-rainbow.toml
# export STARSHIP_CONFIG=~/.config/starship/starship-jetpack.toml
```

### Tmux Customization
Modify plugin settings in `.tmux.conf`:
```bash
# Float window settings
set -g @floax-width '80%'
set -g @floax-height '80%'
set -g @floax-bind 'p'
```

## 🎯 Quick Reference

### Most Used Commands
```bash
# Session Management
sd                    # Fuzzy connect to session (sesh + fzf)
Alt+s                 # Quick session selector (zsh keybind)
sesh-dashboard        # Comprehensive session overview
ta                    # Attach to tmux

# File Operations
fcd                   # Fuzzy directory navigation
fv                    # Fuzzy file selection + edit
f                     # Yazi file manager with cd
ls                    # Enhanced listing (eza)

# Git Workflow
gs                    # Git status
gc "message"          # Quick commit
gp                    # Push current branch
glog                  # Enhanced git log

# Development
n                     # Open Neovim
conf                  # Edit dotfiles
no                    # Open notes (Obsidian)
```

### Essential Keybinds
```bash
# Window Management (OmniWM)
cmd+jkl              # Switch workspaces 1-3
shift+ctrl+hjkl      # Focus windows
shift+ctrl+w         # Toggle fullscreen

# Tmux (Prefix: Ctrl+A)
C-a T                # Session switcher
C-a hjkl             # Navigate panes
C-a sv               # Split panes

# Neovim
<leader>sf           # Find files (telescope)
<leader>gg           # Git interface (neogit)
<leader>e            # File manager (mini.files)
jk                   # Exit insert mode
```

**📖 Complete Reference**: See [Keybinds Documentation](docs/KEYBINDS.md) for full listings

### Validation & Maintenance
```bash
# System Health Checks
sesh list                                 # Check sesh sessions (manual)
~/.config/sketchybar/test_sketchybar.sh   # Test SketchyBar plugins

# Service Management
pkill -x OmniWM; sleep 1; open -a OmniWM  # Restart window manager
killall borders && borders &              # Restart window borders
sketchybar --reload                       # Reload menu bar
exec zsh                                  # Reload shell config
```

**🔧 Troubleshooting**: See [Maintenance Guide](docs/MAINTENANCE.md) for detailed procedures

## 🔍 File Highlights

### Configuration Files
- `ghostty/config` - Terminal appearance and behavior
- `karabiner/karabiner.json` - Simple keyboard remapping rules
- `kanata/kanata.kbd` - Advanced keyboard remapping with home row mods
- `omniwm/settings.luau`, `omniwm/init.luau` - OmniWM window manager
- `aerospace/aerospace.toml` - AeroSpace, the fallback window manager
- `borders/bordersrc` - JankyBorders window borders
- `tmux/.tmux.conf` - Terminal multiplexer setup
- `zsh/.zshrc` - Shell configuration and aliases

### Special Features
- **OmniWM**: Tiling window management with dwindle and scrolling layouts
- **JankyBorders**: Visual window borders (green active, gray inactive)
- **SketchyBar Plugins**: 40 custom status bar plugins in `sketchybar/plugins/`
- **Starship Themes**: 5 different prompt configurations
- **Tmux Plugins**: Auto-installing plugin manager with 10 plugins
- **Neovim**: 37 plugin configuration files (separate repo at github.com/cyperx84/nvim)
- **Local LLM**: Gemma 4 on MLX (see `docs/MLX_GEMMA_SETUP.md`)

## 🤝 Contributing

Feel free to fork this repository and adapt it to your needs. If you have improvements or suggestions:

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

## 🙏 Acknowledgments

- [nvim-lua/kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) - Neovim configuration base
- [Catppuccin](https://github.com/catppuccin) - Beautiful color schemes
- The amazing macOS community for tool development

---

*This dotfiles setup represents years of refinement for optimal productivity and aesthetics on macOS.*

---

## Author

**cyperx** - [GitHub Profile](https://github.com/cyperx84)

For issues or contributions, visit the [dotfiles repository](https://github.com/cyperx84/dotfiles).
