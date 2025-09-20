# tmux to shpool Command Reference

## Quick Command Comparison

| tmux Command | shpool + WM Equivalent | Notes |
|--------------|------------------------|--------|
| `tmux` | `sp` | Create/attach to session |
| `tmux new -s name` | `ssh dev.name` | Named session |
| `tmux attach -t name` | `ssh dev.name` | Attach to existing |
| `tmux ls` | `spl` or `shpool list` | List sessions |
| `tmux kill-session -t name` | `spk name` | Kill session |
| `tmux detach` | `Ctrl+Space Ctrl+D` | Detach (in Neovim) |
| `Ctrl+B D` | `Ctrl+Space Ctrl+D` | Detach shortcut |
| `Ctrl+B C` | Open new terminal | New window |
| `Ctrl+B %` | Terminal/WM split | Vertical split |
| `Ctrl+B "` | Terminal/WM split | Horizontal split |
| `Ctrl+B [` | Native scroll | Copy mode |
| `Ctrl+B W` | `sps` (with fzf) | Window picker |
| `Ctrl+B S` | `sps` | Session picker |

## Detailed Mappings

### Session Management

**Creating Sessions**
```bash
# tmux
tmux new -s myproject
tmux new -s myproject -d  # detached

# shpool
ssh dev.myproject
sp myproject
```

**Listing Sessions**
```bash
# tmux
tmux ls

# shpool
spl
ssh server 'shpool list'
```

**Attaching to Sessions**
```bash
# tmux
tmux attach -t myproject
tmux a -t myproject

# shpool
ssh dev.myproject
sp myproject
```

**Killing Sessions**
```bash
# tmux
tmux kill-session -t myproject

# shpool
spk myproject
ssh server 'shpool kill myproject'
```

### Window Management

**New Window**
```bash
# tmux
Ctrl+B C

# shpool/WM
# Open new terminal window/tab
Cmd+T (macOS)
Ctrl+Shift+T (Linux)
```

**Switch Windows**
```bash
# tmux
Ctrl+B 0-9  # by number
Ctrl+B N/P  # next/previous

# Terminal/WM
Cmd+1-9 (macOS)
Ctrl+Tab (most terminals)
Alt+1-9 (Linux WM)
```

**Split Panes**
```bash
# tmux
Ctrl+B %  # vertical
Ctrl+B "  # horizontal

# Terminal/WM
# Depends on terminal:
# Kitty: Cmd+Enter
# iTerm2: Cmd+D / Cmd+Shift+D
# WM: Mod+V / Mod+H
```

### Copy Mode & Scrolling

**Enter Copy Mode**
```bash
# tmux
Ctrl+B [

# shpool
# Just use native terminal scrolling
# Mouse wheel or Page Up/Down
```

**Copy Text**
```bash
# tmux
# In copy mode: Space, move, Enter

# shpool
# Native terminal selection
# Click and drag with mouse
```

### Advanced Features

**Send Commands to Session**
```bash
# tmux
tmux send-keys -t session "command" Enter

# shpool
spe session "command"
ssh server "shpool attach session -c 'command'"
```

**Synchronized Panes**
```bash
# tmux
Ctrl+B : setw synchronize-panes on

# shpool
# Use broadcast function:
broadcast "command"
```

**Save/Restore Layout**
```bash
# tmux
# tmux-resurrect plugin

# shpool
# Use project() function
# Or window manager saved layouts
```

## Workflow Differences

### tmux Workflow
1. SSH to server
2. Start tmux
3. Create windows/panes
4. Work in tmux environment
5. Detach when done

### shpool Workflow
1. SSH directly to named sessions
2. Use local window manager for layout
3. Each terminal = separate SSH connection
4. Sessions persist automatically
5. Detach with keybinding or close terminal

## Feature Comparison

| Feature | tmux | shpool + WM |
|---------|------|-------------|
| Session persistence | ✅ Built-in | ✅ shpool |
| Window splits | ✅ Virtual | ✅ Native WM/Terminal |
| Tabs | ✅ Virtual | ✅ Native Terminal |
| Copy/Paste | ⚠️ Copy mode | ✅ Native |
| Mouse support | ⚠️ Configurable | ✅ Always native |
| Scrollback | ⚠️ Limited | ✅ Native unlimited |
| Graphics protocols | ❌ Not supported | ✅ Full support |
| Performance | ⚠️ Translation overhead | ✅ Direct |
| Remote splits | ✅ Easy | ⚠️ Multiple SSH |
| Learning curve | 📈 Steep | 📉 Gradual |

## Migration Tips

1. **Start Simple**: Replace one tmux session at a time
2. **Use Aliases**: Create muscle memory with similar commands
3. **Leverage Terminal**: Learn your terminal's native features
4. **Automate Layouts**: Use `project()` function for common setups
5. **Keep tmux**: For emergencies or complex remote scenarios

## When to Still Use tmux

- Extremely limited bandwidth (one SSH connection)
- Working on servers without shpool
- Need synchronized panes frequently
- Complex session sharing with others
- Emergency recovery situations

## Quick Reference Card

```bash
# Daily driver commands
sp          # Quick session (current dir name)
sps         # Interactive session picker
spl         # List all sessions
spk <name>  # Kill a session
health      # Check setup

# Project work
project     # Launch project workspace
gits        # Git branch session

# Advanced
spe <session> <cmd>  # Run command
dash        # Monitor sessions
broadcast "cmd"      # Run everywhere
```

Remember: The goal is not to replicate tmux exactly, but to achieve the same outcomes with better integration and fewer limitations.
