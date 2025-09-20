# Replacing tmux with shpool + Window Manager

This guide explains how to replace tmux with a combination of shpool (for session persistence) and your terminal/window manager (for window management).

## Overview

The replacement strategy uses:
- **shpool**: Handles session persistence (detach/attach functionality)
- **SSH config**: Automatic session attachment
- **Window Manager**: Native window/tab management
- **autossh**: Persistent connections

## Installation & Setup

### 1. Install shpool on your remote server

```bash
# Using cargo
cargo install shpool

# Or download from releases
# https://github.com/shell-pool/shpool/releases
```

### 2. Configure SSH for automatic session attachment

Add to `~/.ssh/config`:

```ssh
Host *
    ServerAliveInterval 60
    ServerAliveCountMax 3

Host = dev.*
    HostName YOUR_SERVER_IP
    User YOUR_USERNAME
    IdentityFile ~/.ssh/id_ed25519
    # Auto-attach to shpool session based on hostname
    RemoteCommand shpool attach -f %k
    RequestTTY yes
    # Share SSH connections for efficiency
    ControlPath ~/.ssh/cm-%r@%h:%p
    ControlMaster auto
    ControlPersist 10m
```

### 3. Create named sessions

Now you can SSH directly into named sessions:

```bash
ssh dev.project1  # Creates/attaches to "project1" session
ssh dev.api       # Creates/attaches to "api" session
ssh dev.frontend  # Creates/attaches to "frontend" session
```

### 4. Use autossh for persistent connections

Keep connections alive through network drops:

```bash
autossh -M 0 dev.project1
```

### 5. Configure Neovim keybindings

Add detach keybinding to your Neovim config:

```lua
-- Detach from shpool session
vim.keymap.set({ "n", "v", "i", "t" }, "<C-space><C-d>", function()
    vim.cmd("!shpool detach")
end)

-- Fix terminal resize issues
vim.keymap.set("n", "<leader>l", function()
    io.stdout:write("\027[?2048h")
end)
```

## Window Management Strategies

### Local Development
- **Terminal tabs**: Use native tabs in Ghostty, Kitty, Alacritty, etc.
- **Window manager splits**: Use i3, Sway, or your WM's tiling features
- **Terminal multiplexer features**: Some terminals (Kitty) have built-in splits

### Remote Development
- Create multiple SSH connections to different shpool sessions
- Use your local window manager to arrange terminal windows
- Each window = separate SSH connection to a named session

## Useful Shell Aliases

Add to your shell config:

```bash
# Quick session access
alias dev-api="autossh -M 0 dev.api"
alias dev-web="autossh -M 0 dev.web"
alias dev-db="autossh -M 0 dev.db"

# List all shpool sessions
alias spl="ssh YOUR_SERVER 'shpool list'"

# Kill a session
spkill() {
    ssh YOUR_SERVER "shpool kill $1"
}
```

## Benefits Over tmux

1. **Native scrollback** - No more tmux copy mode
2. **Better color support** - No TERM variable issues
3. **Modern protocol support** - Kitty graphics protocol works
4. **Simpler stack** - Fewer layers between you and programs
5. **Better notifications** - Terminal notifications work properly
6. **Native mouse support** - Copy/paste works as expected

## Known Issues & Workarounds

### Terminal resize in Neovim
- Use the `<leader>l` keybinding defined above to fix resize issues

### No multiplayer support
- Can't attach multiple clients to the same session simultaneously
- Each client needs its own session

### Session management
- Need to manually manage session names
- Consider a naming convention like: project.purpose (e.g., myapp.frontend)

## Migration Checklist

- [ ] Install shpool on all remote servers
- [ ] Update SSH config with auto-attach pattern
- [ ] Create shell aliases for common sessions
- [ ] Configure terminal for better window management
- [ ] Set up window manager keybindings for quick terminal creation
- [ ] Update Neovim config with detach keybinding
- [ ] Test autossh for persistent connections

## Example Workflow

1. Start your day:
   ```bash
   autossh -M 0 dev.project1  # Main project window
   autossh -M 0 dev.api       # API development
   autossh -M 0 dev.logs      # Log monitoring
   ```

2. Arrange windows using your window manager

3. Work normally, detach with `<C-space><C-d>` when needed

4. Sessions persist across disconnections

5. Reattach by running the same ssh commands

## References

- [Original article](https://bower.sh/you-might-not-need-tmux)
- [shpool GitHub](https://github.com/shell-pool/shpool)
- [autossh man page](https://linux.die.net/man/1/autossh)
