# shpool Advanced Features: Recording & Language Templates

This package adds two powerful features to your shpool workflow:
1. **Session Recording** - Record, replay, and share terminal sessions
2. **Language Templates** - Instant development environments for Python, Node.js, Ruby, Go, Rust, and more

## 🚀 Quick Start

### Install Everything
```bash
chmod +x /Users/nuin/Projects/install-advanced-features.sh
./install-advanced-features.sh
source ~/.bashrc
```

### Try It Out
```bash
# Interactive menu
shpool-dev

# Auto-setup current project
lang auto

# Record a session
spr record my-work

# Create a Python project
new_project python my-api
```

## 📹 Session Recording

Record terminal sessions for debugging, documentation, or knowledge sharing.

### Features
- Record any shpool session
- Replay recordings at original speed
- Export to GIF/SVG/MP4 for sharing
- Auto-record important sessions (*debug*, *fix*, etc.)
- Interactive recording browser

### Basic Usage
```bash
# Start recording
spr record session-name

# List recordings
spr list

# Replay a recording
spr play session-name

# Interactive browser
spr browse

# Export to GIF
spr export session-name gif
```

### Advanced Recording
```bash
# Record while creating session
sp my-debug rec

# Auto-clean old recordings (>30 days)
spr clean

# Check recording dependencies
check_recording_deps
```

## 🚀 Language Templates

Create complete development environments with language-specific sessions.

### Supported Languages
- **Python** - Virtual env, IPython REPL, server session
- **Node.js** - npm/yarn, dev server, test runner
- **Ruby** - rbenv/rvm, Rails console, server
- **Go** - Module support, build/run sessions
- **Rust** - Cargo integration, watch mode
- More coming: Java, PHP, Elixir

### Basic Usage
```bash
# Create Python environment
lang python my-project

# Auto-detect from files
lang auto

# Quick aliases
pydev    # Python environment
nodedev  # Node.js environment
rubydev  # Ruby environment
```

### What You Get

Each language creates multiple purpose-built sessions:

**Python Example:**
- `project-main` - Editor with venv activated
- `project-repl` - IPython with common imports  
- `project-server` - Ready for Flask/Django/FastAPI

**Node.js Example:**
- `project-main` - Editor with correct Node version
- `project-server` - Dev server with hot reload
- `project-test` - Test runner and REPL

### Project Creation
```bash
# Complete project setup
new_project python weather-api

# Creates:
# - Directory structure
# - Git repository
# - Language template files
# - Development sessions
```

## 📚 Learning Resources

### Interactive Tutorial
```bash
chmod +x /Users/nuin/Projects/shpool-tutorial.sh
./shpool-tutorial.sh
```

Takes ~5-10 minutes and covers:
- Recording basics
- Language environments
- Auto-detection
- Best practices

### Quick Reference
- **Cheat Sheet**: `/Users/nuin/Projects/shpool-cheatsheet.md`
- **In-terminal help**: `shpool-dev`
- **Command reference**: `cat ~/.shpool-quickref.txt`

## 🔧 Configuration

### Environment Variables
```bash
# Recording format (typescript or asciinema)
export RECORD_FORMAT="asciinema"

# Custom recording directory
export RECORD_DIR="$HOME/.recordings"

# Remote server for shpool
export REMOTE_SERVER="your.server.com"
```

### File Locations
```
~/.shpool-recordings/   # Session recordings
~/.shpool-templates/    # Language templates
~/.shpool-quickref.txt  # Quick reference
```

## 📦 Dependencies

### Required
- shpool (on remote server)
- SSH with proper config

### Optional but Recommended
```bash
brew install fzf        # Interactive selection
brew install asciinema  # Better recording format
brew install jq         # JSON processing
brew install watch      # Live monitoring

# For GIF export
cargo install --git https://github.com/asciinema/agg

# For SVG export  
npm install -g svg-term-cli
```

## 💡 Tips & Tricks

### Auto-Recording
Sessions matching these patterns automatically record:
- `*debug*`
- `*fix*`  
- `*hotfix*`
- `*production*`

### Project Organization
Use consistent naming:
```
myapp-main     # Primary development
myapp-server   # Dev server
myapp-test     # Testing
myapp-logs     # Log monitoring
```

### Workflow Example
```bash
# 1. Setup project
cd ~/code/my-project
lang auto

# 2. Work across sessions
# Terminal 1: ssh dev.my-project-main
# Terminal 2: ssh dev.my-project-server
# Terminal 3: ssh dev.my-project-test

# 3. Record important work
sp my-project-debug rec

# 4. Share knowledge
spr export my-project-debug gif
```

## 🐛 Troubleshooting

### Common Issues

**Recording not working?**
```bash
check_recording_deps
```

**Language not detected?**
```bash
# Manually specify
lang python my-project
```

**Connection issues?**
```bash
health  # Check SSH and shpool status
```

## 🤝 Contributing

The scripts are modular and extensible:
- Add languages in `shpool-languages.sh`
- Customize templates in `~/.shpool-templates/`
- Extend recording formats in `shpool-recording.sh`

## 📄 File List

- `install-advanced-features.sh` - Main installer
- `shpool-recording.sh` - Recording system
- `shpool-languages.sh` - Language templates
- `shpool-tutorial.sh` - Interactive tutorial
- `shpool-cheatsheet.md` - Quick reference
- `tmux-replacement-*.md` - Original guides

---

Built on top of the [tmux replacement workflow](https://bower.sh/you-might-not-need-tmux) using shpool for session persistence and native terminal features for better developer experience.
