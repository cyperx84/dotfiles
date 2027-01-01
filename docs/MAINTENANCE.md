# Dotfiles Maintenance Guide

> **🔧 Quick Navigation**
> [Validation Scripts](#validation-scripts) • [Troubleshooting](#troubleshooting) • [Service Management](#service-management) • [Updates & Upgrades](#updates--upgrades) • [Common Issues](#common-issues)

## Overview

This guide provides comprehensive maintenance procedures for the dotfiles system, including validation scripts, troubleshooting workflows, and service management. All procedures are designed to be both human and agent executable.

---

## Validation Scripts

### 🧪 System Validation Commands

**Complete System Check**:
```bash
# Run all validation scripts
~/.config/sketchybar/test_sketchybar.sh            # SketchyBar plugins
~/.config/sketchybar/plugin_health_monitor.sh test # Plugin health
sesh list                                           # Sesh sessions (manual check)

# Quick service status check
brew services list | grep sketchybar
pgrep -lx OmniWM    # Check OmniWM status
pgrep -l borders    # Check JankyBorders status
```

### 📋 Sesh Validation

**⚠️ NOTE**: The `~/bin/validate_sesh.sh` script was **REMOVED** in Oct 2025 migration.

**Manual Validation**:
```bash
# Check sesh configuration and sessions
sesh list  # Should show sessions without errors

# Verify sesh.toml syntax
cat ~/.config/sesh/sesh.toml  # Check for syntax errors

# Test session switching
sesh connect <session-name>
```

**What to check manually**:
- Configuration syntax (`~/.config/sesh/sesh.toml`)
- Session definitions load correctly
- Essential tool dependencies (tmux, fzf, eza, yazi, nvim) are installed
- Session previews display correctly (FZF integration)

### 🎨 SketchyBar Validation
**Scripts**: Multiple testing utilities in `~/.config/sketchybar/`

**Core Testing**:
```bash
# Validate the active SbarLua configuration and core runtime helpers
~/.config/sketchybar/test_sketchybar.sh

# Health monitoring (all monitored helpers or one active helper)
~/.config/sketchybar/plugin_health_monitor.sh test
~/.config/sketchybar/plugin_health_monitor.sh test docker
~/.config/sketchybar/plugin_health_monitor.sh report
```

**Debugging Tools**:
```bash
# Full debugging session
~/.config/sketchybar/debug_sketchybar.sh

# Debug a specific active runtime helper
~/.config/sketchybar/debug_sketchybar.sh plugin docker

# Monitor plugins in real-time
~/.config/sketchybar/debug_sketchybar.sh monitor
```

**Helper Binary Validation**:
```bash
# Recompile helper if needed
cd ~/.config/sketchybar/helper && make clean && make
```

---

## Service Management

### 🚀 Core Services

**Start Services**:
```bash
# Window management (Application, not Homebrew service)
open -a OmniWM

# Window borders
borders &

# Menu bar
brew services start sketchybar

# Check status
pgrep -lx OmniWM
pgrep -l borders
brew services list | grep sketchybar
```

**Restart Services** (after config changes):
```bash
# Individual restarts
pkill -x OmniWM; sleep 1; open -a OmniWM  # Only if it is hung; config reloads on save
killall borders && borders &             # Restart window borders
brew services restart sketchybar

# Quick reload (within active session)
# OmniWM reloads its config on save
sketchybar --reload              # SketchyBar only
```

**Stop Services**:
```bash
pkill -x OmniWM                  # Stop OmniWM
killall borders                  # Stop borders
brew services stop sketchybar
```

### 🔄 Configuration Reloading

**Without Service Restart**:
```bash
# SketchyBar
sketchybar --reload

# Tmux (from within tmux)
tmux source-file ~/.tmux.conf
# or: C-a r (if using tmux prefix binding)

# Zsh
exec zsh
# or: source ~/.zshrc

# OmniWM
# Reloads on save, no command needed. Check it is responding:
omniwmctl ping
# Check Console.app for "OmniWM" if errors occur
```

---

## Troubleshooting

### 🔍 Diagnostic Workflows

**Window Management Issues**:
```bash
# 1. Check OmniWM is running and responding
pgrep -lx OmniWM
omniwmctl ping
# It will not manage windows while AeroSpace is running
pgrep -lx AeroSpace

# 2. Check if borders is running
pgrep -l borders

# 3. Check permissions
# System Settings > Privacy & Security
# OmniWM needs both Accessibility and Input Monitoring

# 4. Restart OmniWM
pkill -x OmniWM; sleep 1; open -a OmniWM

# 5. Restart borders
killall borders && borders &

# 6. Check OmniWM logs (if issues occur)
# Open Console.app and filter for "OmniWM"

# 7. Verify configuration files exist
ls -la ~/.config/omniwm/

# 8. Fall back to AeroSpace
pkill -x OmniWM; open -a AeroSpace
```

**SketchyBar Issues**:
```bash
# 1. Run health check
~/.config/sketchybar/plugin_health_monitor.sh test

# 2. Check specific plugin
~/.config/sketchybar/test_sketchybar.sh <plugin_name>

# 3. Reload configuration
sketchybar --reload

# 4. Check plugin dependencies
~/.config/sketchybar/plugin_health_monitor.sh deps

# 5. Debug mode
~/.config/sketchybar/debug_sketchybar.sh
```

**Temperature Plugin Issues (M4 Mac)**:
```bash
# Check current temperature reading
cat /tmp/sketchybar_temp_cache

# Test temperature plugin directly
CONFIG_DIR="$HOME/.config/sketchybar" NAME="temperature" bash ~/.config/sketchybar/plugins/temperature.sh

# Verify smctemp is installed (required for accurate M4 readings)
which smctemp || brew tap narugit/tap && brew install narugit/tap/smctemp

# Check heatsink temperature (what we display)
smctemp -l | grep TH0x

# View all available temperature sensors
smctemp -l | grep -E "^  T[A-Za-z0-9]+"

# Compare die hotspot vs heatsink (die is always higher)
echo "Die hotspot (TCMb):"; smctemp -l | grep TCMb
echo "Heatsink (TH0x):"; smctemp -l | grep TH0x

# If temperature seems wrong, clear cache and reload
rm -f /tmp/sketchybar_temp_cache && sketchybar --reload
```

**Note**: On M4 Macs, die sensors (TCMb) report 90-100°C even at idle - this is normal for modern chips. The temperature plugin uses heatsink temperature (TH0x, ~50-60°C) which is more representative of actual thermal state.

**Terminal/Tmux Issues**:
```bash
# 1. Check Ghostty configuration
# Look for syntax errors in ~/.config/ghostty/config

# 2. Validate tmux configuration
tmux source-file ~/.tmux.conf

# 3. Check plugin installation (tmux)
~/.tmux/plugins/tpm/bin/install_plugins

# 4. Test terminal capabilities
echo $TERM
tput colors
```

**Neovim Issues**:
```bash
# 1. Check health
nvim --cmd "checkhealth"

# 2. Plugin issues
nvim --cmd "Lazy sync"

# 3. LSP issues
nvim --cmd "LspInfo"

# 4. Clean start (backup config first)
mv ~/.local/share/nvim ~/.local/share/nvim.backup
```

### 🔧 Session Management Issues

**Sesh Problems**:
```bash
# 1. Validate configuration (manual)
sesh list

# 2. Check sesh availability
which sesh
sesh --version

# 3. Test basic functionality
sesh list

# 4. Check session switching
sesh connect <session-name>
```

**Tmux/Session Issues**:
```bash
# 1. Check running sessions
tmux list-sessions

# 2. Kill problematic sessions
tmux kill-session -t session_name
tmux kill-server  # Nuclear option

# 3. Check tmux configuration
tmux source-file ~/.tmux.conf

# 4. Plugin issues
~/.tmux/plugins/tpm/bin/install_plugins
```

---

## Updates & Upgrades

### 📦 System Updates

**Homebrew Maintenance**:
```bash
# Update package definitions
brew update

# Upgrade all packages
brew upgrade

# Clean up old versions
brew cleanup

# Check for issues
brew doctor
```

**Plugin Updates**:
```bash
# Tmux plugins
# In tmux: prefix + U (update all plugins)
# Or manually: ~/.tmux/plugins/tpm/bin/update_plugins

# Neovim plugins
nvim --cmd "Lazy sync"

# SketchyBar (manual update)
cd ~/.config/sketchybar && git pull
```

### 🔄 Configuration Updates

**After Updating Dotfiles**:
```bash
# 1. Pull latest changes
cd ~/dotfiles && git pull

# 2. Re-stow configurations
stow -R */  # Restow all configurations

# 3. Restart services (OmniWM reloads its config by itself)
brew services restart sketchybar

# 4. Reload shell
exec zsh

# 5. Validate
sesh list  # Manual check (validate_sesh.sh removed Oct 2025)
~/.config/sketchybar/test_sketchybar.sh
```

**Stow Management**:
```bash
# Check what's stowed
stow --list

# Remove and re-add specific component
stow -D component_name
stow component_name

# Handle conflicts
stow --adopt component_name  # Adopt existing files
```

---

## Common Issues

### ❌ Window Management Not Working

**Symptoms**: Keybinds not responding, windows not tiling
**Solutions**:
1. **Check Accessibility Permissions**:
   - System Settings > Privacy & Security
   - Enable OmniWM under both Accessibility and Input Monitoring
   - Quit AeroSpace if it is running; OmniWM will not run alongside it

2. **Restart OmniWM**:
   ```bash
   pkill -x OmniWM; sleep 1; open -a OmniWM
   ```

3. **Restart JankyBorders** (if borders not showing):
   ```bash
   killall borders && borders &
   ```

4. **Check Configuration**:
   - Check Console.app for "OmniWM" errors if issues occur
   - Verify config files: `~/.config/omniwm/settings.luau` and `init.luau`
   - `git diff mac/omniwm` shows anything OmniWM's settings window changed

5. **Fall back to AeroSpace**:
   ```bash
   pkill -x OmniWM; open -a AeroSpace
   ```

### ❌ SketchyBar Not Displaying

**Symptoms**: Menu bar missing or plugins not working
**Solutions**:
1. **Restart SketchyBar**:
   ```bash
   brew services restart sketchybar
   ```

2. **Check Plugin Health**:
   ```bash
   ~/.config/sketchybar/plugin_health_monitor.sh test
   ```

3. **Rebuild Helper Binary**:
   ```bash
   cd ~/.config/sketchybar/helper && make clean && make
   ```

### ❌ Terminal Colors/Fonts Issues

**Symptoms**: Wrong colors, missing ligatures, font rendering issues
**Solutions**:
1. **Check Font Installation**:
   ```bash
   fc-list | grep -i monaspace
   ```

2. **Verify Ghostty Config**:
   ```bash
   # Check for syntax errors in ~/.config/ghostty/config
   ```

3. **Reset Terminal**:
   ```bash
   # Close all terminal windows and restart Ghostty
   ```

### ❌ Keyboard Remapping Not Working

**Symptoms**: Caps lock still caps lock, modifier keys not working
**Solutions**:
1. **Karabiner-Elements Issues**:
   - Check if app is running in System Preferences
   - Restart Karabiner-Elements service

2. **Kanata Issues** (PRIMARY):
   ```bash
   # Check if kanata service is running
   sudo launchctl print system/com.example.kanata | grep "state ="
   ps aux | grep kanata | grep -v grep

   # Verify binary path (should be Homebrew symlink)
   ls -la /opt/homebrew/bin/kanata

   # Restart kanata service
   sudo launchctl kickstart -k system/com.example.kanata

   # Check system logs for errors
   log show --predicate 'process == "kanata"' --last 10m
   ```

3. **Permission Issues**: kanata needs **TWO** separate TCC grants for `/opt/homebrew/bin/kanata`, both in System Settings > Privacy & Security:
   - **Input Monitoring** — read the physical keyboard
   - **Accessibility** — inject the remapped events (the commonly-missed second one)

### ❌ Kanata Stops Working After `brew upgrade`

**Symptoms**: Kanata was working, then stops after running `brew upgrade kanata`. Home row mods, caps lock remapping, etc. all stop functioning. The LaunchDaemon crash-loops (relaunches every ~7s via `KeepAlive`); logs cycle through permission errors.

**Root Cause**: `brew upgrade kanata` replaces the binary at `/opt/homebrew/bin/kanata`. macOS TCC (Transparency, Consent, and Control) tracks permissions by binary path/hash, so a new binary **invalidates both grants**. kanata surfaces them **one at a time**, in order — so fixing only Input Monitoring reveals the Accessibility error next, and it *looks* like the fix didn't work.

Log tells you which permission is currently missing:
- `failed to open keyboard device(s): kanata needs macOS Input Monitoring permission` → grant #1
- `failed to open keyboard device(s): kanata needs macOS Accessibility permission` (same as `IOHIDDeviceOpen error: (iokit/common) not permitted`, kanata issue #1211) → grant #2

**Fix** — re-grant **both**, in order:
1. **System Settings > Privacy & Security > Input Monitoring**: remove any stale `/opt/homebrew/bin/kanata` entry, re-add it (`+`, then Cmd+Shift+G to paste the path), enable it.
2. **System Settings > Privacy & Security > Accessibility**: do the same — remove stale entry, re-add `/opt/homebrew/bin/kanata`, enable it.
3. `KeepAlive` relaunches the daemon automatically within ~7s; no kickstart needed. To force it: `sudo launchctl kickstart -k system/com.example.kanata`
4. Confirm it's actually intercepting (not just running). Tail the logs and verify a **clean** loop entry with no trailing permission error:
   ```bash
   tail -20 /tmp/kanata.out.log   # want: "entering the processing loop" + "virtual_hid_keyboard_ready true"
   tail -5  /tmp/kanata.err.log   # want: no ERROR newer than the last loop entry
   ps -o etime,command -p $(pgrep -f /opt/homebrew/bin/kanata)   # uptime should exceed the ~7s crash cycle
   ```

**Prevention**: After any `brew upgrade kanata`, re-check **both** Input Monitoring *and* Accessibility before assuming kanata is broken for other reasons. The Homebrew-symlink path (never a Cellar path) reduces how often this happens but does not eliminate it.

### ❌ Session Management Problems

**Symptoms**: Sesh not finding sessions, tmux issues
**Solutions**:
1. **Validate Sesh**:
   ```bash
   sesh list  # Manual validation (script removed Oct 2025)
   ```

2. **Check Dependencies**:
   ```bash
   which sesh tmux fzf
   ```

3. **Reset Tmux**:
   ```bash
   tmux kill-server  # Kill all sessions
   # Restart fresh
   ```

---

## Maintenance Schedule

### 🗓️ Regular Maintenance

**Weekly**:
- Run `brew update && brew upgrade`
- Run validation scripts
- Check service status

**Monthly**:
- Update Neovim plugins (`Lazy sync`)
- Update tmux plugins (prefix + U)
- Review and clean old sessions

**After System Updates**:
- Restart all services
- Re-verify accessibility permissions
- Run full validation suite

---

## Emergency Recovery

### 🚨 Complete System Reset

**If everything breaks**:
```bash
# 1. Stop all services
pkill -x OmniWM
killall borders
brew services stop sketchybar

# 2. Backup current config
cp -r ~/.config ~/.config.backup.$(date +%Y%m%d)

# 3. Re-stow from scratch
cd ~/dotfiles/mac
stow -D zsh tmux ghostty omniwm aerospace borders sketchybar kanata karabiner sesh starship hammerspoon
stow zsh tmux ghostty omniwm aerospace borders sketchybar kanata karabiner sesh starship hammerspoon

# 4. Restart services
open -a OmniWM
borders &
brew services start sketchybar

# 5. Restart shell
exec zsh

# 6. Validate everything
sesh list  # Manual check (validate_sesh.sh removed Oct 2025)
~/.config/sketchybar/test_sketchybar.sh
```

### 🔙 Rollback Procedure

**If new changes break system**:
```bash
# 1. Git rollback
cd ~/dotfiles
git log --oneline  # Find last working commit
git reset --hard <commit_hash>

# 2. Re-stow
cd ~/dotfiles/mac
stow -D zsh tmux ghostty omniwm aerospace borders sketchybar kanata karabiner sesh starship hammerspoon
stow zsh tmux ghostty omniwm aerospace borders sketchybar kanata karabiner sesh starship hammerspoon

# 3. Restart services and validate
```

---

## Related Documentation

- **[Components Guide](COMPONENTS.md)** - Detailed component information
- **[Troubleshooting Keybinds](KEYBINDS.md)** - Key binding reference
- **[Workflow Guides](WORKFLOW_GUIDES.md)** - Integration workflows
- **[AGENTS.md](../AGENTS.md)** - Agent guidance and guidelines

---

*This maintenance guide ensures system reliability and provides systematic approaches to common issues. Keep this guide updated as new components are added or procedures change.*

---

## Author

**cyperx** - [GitHub Profile](https://github.com/cyperx84)

For issues or contributions, visit the [dotfiles repository](https://github.com/cyperx84/dotfiles).
