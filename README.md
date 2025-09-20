# Modern Shpool Session Manager

A clean, simple, and reliable session management system using shpool - a modern alternative to tmux that works with your native terminal.

## 🚀 Getting Started

### Option 1: Interactive Menu System
```bash
./start.sh
```
Launches a user-friendly menu to guide you through installation, setup, and usage.

### Option 2: Quick Install
```bash
./install.sh
```

### Option 3: Full Menu Interface
```bash
./menu.sh
```
Complete menu-driven interface for all features once installed.

The installer will:
- Download and install shpool automatically
- Set up shell integration (bash/zsh/fish)
- Create helper scripts and commands
- Configure everything for you

## ✨ What You Get

### Core Commands
```bash
sp [name]     # Create/attach session (default: current directory name)
spl           # List all sessions  
spk <name>    # Kill session
sps           # Interactive picker (with fzf)
spst          # Enhanced status display
```

### Workspaces
```bash
workspace myproject    # Create multi-session workspace
spgit                  # Git-aware session names
spdev web             # Development presets
```

### Language Support
```bash
lang auto             # Auto-detect project type and create workspace
lang python myapi     # Create Python workspace (main, repl, test)
lang javascript app   # Create JS workspace (main, server, test)
```

### Session Recording
```bash
spr record mysession  # Start recording
spr play mysession    # Replay recording
spr list              # List all recordings
```

### Advanced Tools
```bash
sp-tui               # Text-based UI for session management
sp-config            # Configuration management
sp-status            # System status dashboard
```

### Navigation & Menus
```bash
./start.sh           # Launch interactive getting started menu
./menu.sh            # Complete feature menu system
sph                  # Quick help in terminal
```

## 🎯 Why Shpool?

**Compared to tmux:**
- ✅ Works with native terminal features (scrollback, mouse, graphics)
- ✅ No complex configuration needed
- ✅ Better performance (no terminal emulation layer)
- ✅ Modern architecture designed for today's terminals
- ✅ Simpler mental model

**What shpool does:**
- Session persistence across disconnections
- Process management and cleanup
- Simple attach/detach workflow

**What your terminal does:**
- Splits, tabs, scrollback, search
- Mouse support, clipboard integration
- Graphics protocols, true color
- Font rendering, themes

## 📖 Usage Examples

### Basic Session Management
```bash
# Create/attach to a session named after current directory
sp

# Create specific session
sp myproject

# List sessions with nice formatting  
spst

# Interactive session picker
sps
```

### Project Workflows
```bash
# Auto-create workspace for current project
workspace

# Language-specific setup
cd my-python-project
lang auto  # Detects Python, creates main/repl/test sessions

# Git branch-aware sessions
spgit  # Creates session named "repo-branch"
```

### Development Presets
```bash
spdev web    # Web development workspace
spdev api    # API development workspace  
spdev db     # Database session
```

## 🛠️ Installation Options

```bash
./install.sh           # Interactive installation
./install.sh --minimal # Just shpool + basic commands
./install.sh --full    # Everything included
```

## 📁 What Gets Installed

- `~/.local/bin/shpool` - The shpool binary
- `~/.local/bin/sp-*` - Helper scripts
- Shell integration in your `.bashrc`/`.zshrc`
- Optional VSCode integration
- Optional macOS launcher

## 🎨 Customization

### Configuration
```bash
sp-config edit    # Edit shpool config
sp-config reset   # Reset to defaults
```

### Bookmarks
```bash
spbook add work myproject-main    # Save session bookmark
spbook go work                    # Jump to bookmarked session
```

## 🔧 Advanced Features

All advanced features are optional and can be installed separately:

- **Language Templates**: Auto-configured development environments
- **Session Recording**: Record and replay terminal sessions  
- **Enhanced UI**: Text-based session management interface
- **Git Integration**: Branch-aware session management
- **VSCode Integration**: Terminal profiles and tasks

## 🆘 Help & Troubleshooting

```bash
sph           # Quick command reference
sp-status     # System status and diagnostics
sp-config     # Configuration management
```

### Common Issues

**Shpool not found after install?**
```bash
source ~/.bashrc  # or ~/.zshrc
```

**Want tmux compatibility?**
The installer creates a `tmux` wrapper script for basic compatibility.

**Need more features?**
Run the setup scripts in `setup-scripts/` for additional functionality.

## 🏗️ Architecture

This project is built around the philosophy:
- **One tool, one job**: shpool handles session persistence only
- **Leverage native features**: Use your terminal's built-in capabilities  
- **Simple and reliable**: Minimal configuration, maximum functionality
- **Modern design**: Built for today's development workflows

---

**Get started:** `./install.sh`

**Get help:** `sph` or check the `documentation/` folder for guides
