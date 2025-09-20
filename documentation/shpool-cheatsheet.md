# shpool Advanced Features Cheat Sheet

## 📹 Session Recording

### Basic Recording Commands
```bash
spr record [name]        # Start recording session
spr list                 # List all recordings  
spr play <name>          # Replay a recording
spr browse               # Interactive browser (needs fzf)
spr export <n> gif    # Export to GIF/SVG/MP4
spr clean [days]         # Remove old recordings (default: 30)
```

### Recording Workflows
```bash
# Record while creating session
sp project-debug rec

# Auto-record important sessions (automatic for *debug*, *fix*)
spr auto my-session

# Quick aliases
rec                      # Start recording (alias: spr record)
play                     # Play recording (alias: spr play)
```

## 🚀 Language Environments

### Create Language-Specific Sessions
```bash
lang python [project]    # Python: main, repl, server sessions
lang node [project]      # Node.js: main, server, test sessions  
lang ruby [project]      # Ruby: main, console sessions
lang go [project]        # Go: main, run sessions
lang rust [project]      # Rust: main, cargo sessions
lang auto                # Auto-detect from files
```

### Language Aliases
```bash
pydev                    # lang python
nodedev                  # lang node
rubydev                  # lang ruby
godev                    # lang go
rustdev                  # lang rust
```

## 🎯 Project Management

### Complete Project Setup
```bash
new_project python api   # Create project with template
init_project go backend  # Initialize in current directory
quick_start              # Auto-detect and setup current dir
```

### What Each Language Environment Provides

**Python**
- `project-main`: Editor + venv activated + git
- `project-repl`: IPython with common imports
- `project-server`: Ready for Flask/Django/FastAPI

**Node.js**  
- `project-main`: Editor + nvm + package info
- `project-server`: Dev server (auto-detects framework)
- `project-test`: Testing + Node REPL

**Ruby**
- `project-main`: Editor + rbenv/rvm + git
- `project-console`: Rails console or IRB

**Go**
- `project-main`: Editor + GOPATH configured
- `project-run`: Build and run commands ready

**Rust**
- `project-main`: Editor + cargo in PATH
- `project-cargo`: Cargo commands + watch mode

## 📁 File Detection

Language auto-detection looks for:
- **Python**: `requirements.txt`, `setup.py`, `pyproject.toml`
- **Node**: `package.json`
- **Ruby**: `Gemfile`, `Rakefile`
- **Go**: `go.mod`, `go.sum`
- **Rust**: `Cargo.toml`
- **Java**: `pom.xml`, `build.gradle`
- **PHP**: `composer.json`
- **Elixir**: `mix.exs`

## 💡 Pro Tips

### Session Naming Convention
```
project-purpose
myapp-main
myapp-server
myapp-logs
```

### Auto-Recording Triggers
Sessions with these patterns auto-record:
- `*debug*`
- `*fix*`
- `*hotfix*`
- `*production*`

### Quick Workflow
1. `cd ~/myproject`
2. `lang auto` (sets up everything)
3. Open terminals for each session
4. `sp myproject-main rec` (record important work)

### Useful Combinations
```bash
# Record a debugging session
sp api-debug rec

# Browse and replay recordings
spr browse | spr play

# Create project and start coding
new_project python api && ssh dev.api-main

# Export recording for team
spr export debug-2024 gif && slack upload
```

## 🛠️ Configuration

### Recording Settings
```bash
# ~/.bashrc
export RECORD_FORMAT="asciinema"  # or "typescript"
export RECORD_DIR="$HOME/.shpool-recordings"
```

### Template Directory
```bash
~/.shpool-templates/         # Language templates
~/.shpool-recordings/        # Session recordings
```

### Dependencies (Optional)
- `asciinema`: Better recording format
- `agg`: Convert to GIF
- `fzf`: Interactive selection
- `jq`: JSON processing

## 🚨 Troubleshooting

```bash
health                   # Check connection status
check_recording_deps     # Verify recording tools
shpool-dev              # Interactive help menu
cat ~/.shpool-quickref.txt  # Full reference
```

---
*Run `shpool-tutorial.sh` for an interactive tutorial!*
