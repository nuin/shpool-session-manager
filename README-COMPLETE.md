# shpool Advanced Features - Complete Package

This repository contains a comprehensive set of advanced features for the shpool + window manager workflow, replacing tmux with a modern, more powerful setup.

## 🎯 Features Implemented

### 1. ✅ **Session Recording & Playback** 
Record terminal sessions for debugging, documentation, and knowledge sharing.
- Record any session with `spr record`
- Replay at original speed
- Export to GIF/SVG/MP4
- Auto-record debugging sessions
- Interactive browser with fzf

### 2. ✅ **Language-Specific Development Environments**
Instant, optimized development setups for multiple languages.
- Python, Node.js, Ruby, Go, Rust environments
- Multiple purpose-built sessions per language
- Auto-detection from project files
- Project templates and structure

### 3. ❌ **Collaborative Sessions** *(Not implemented)*
Share read-only session views via web.

### 4. ❌ **Smart Session Routing** *(Not implemented)*
Auto-connect to least loaded server.

### 5. ✅ **direnv Integration**
Automatic environment management per session.
- Session-specific configurations
- Automatic environment switching
- Secure secret management
- Project templates

## 📦 Complete File List

### Core tmux Replacement
- `tmux-replacement-workflow.md` - Main guide
- `tmux-replacement-setup.sh` - Basic setup script
- `tmux-replacement-quickwins.sh` - Quick improvements
- `tmux-replacement-advanced.md` - Power user features
- `tmux-to-shpool-reference.md` - Command mapping

### Session Recording
- `shpool-recording.sh` - Recording system
- `shpool-tutorial.sh` - Interactive tutorial
- `shpool-cheatsheet.md` - Quick reference

### Language Templates
- `shpool-languages.sh` - Language environments
- `install-advanced-features.sh` - Combined installer

### direnv Integration
- `shpool-direnv.sh` - Environment management
- `direnv-demo.sh` - Working demonstration
- `install-direnv-integration.sh` - direnv installer
- `direnv-integration-guide.md` - Complete guide

### Documentation
- `README-advanced-features.md` - Features overview
- `README-tmux-replacement.md` - Quick start guide

## 🚀 Installation Order

### 1. Basic tmux Replacement
```bash
chmod +x tmux-replacement-setup.sh
./tmux-replacement-setup.sh
```

### 2. Quick Wins
```bash
chmod +x tmux-replacement-quickwins.sh
./tmux-replacement-quickwins.sh
source ~/.bashrc
```

### 3. Recording + Language Templates
```bash
chmod +x install-advanced-features.sh
./install-advanced-features.sh
source ~/.bashrc
```

### 4. direnv Integration (Optional but Recommended)
```bash
chmod +x install-direnv-integration.sh
./install-direnv-integration.sh
source ~/.bashrc
```

## 💡 Quick Command Reference

### Session Management
```bash
sp [name]      # Create/attach session
sps            # Interactive picker (fzf)
spl            # List sessions
spk <n>     # Kill session
health         # Check setup
```

### Recording
```bash
spr record     # Start recording
spr play       # Replay session
spr browse     # Interactive browser
spr export     # Create GIF/video
```

### Language Environments
```bash
lang python    # Python environment
lang node      # Node.js environment
lang auto      # Auto-detect
new_project    # Complete project setup
```

### Environment Management
```bash
se setup       # Setup direnv
se edit        # Edit environment
envt api       # Add templates
```

## 🎓 Learning Path

1. **Start Simple**: Basic tmux replacement
2. **Add Convenience**: Quick wins for better UX
3. **Record Work**: Session recording for knowledge capture
4. **Language Power**: Instant dev environments
5. **Smart Environments**: direnv for automatic configuration

## 🔧 Customization

All features are modular and customizable:
- Edit `~/.shpool-templates/` for language templates
- Modify `~/.shpool-recordings/` settings
- Customize `~/.envrc` for project environments
- Add your own functions to the shell scripts

## 📊 Feature Comparison

| Feature | tmux | shpool + Addons |
|---------|------|-----------------|
| Session persistence | ✅ | ✅ |
| Window splits | ✅ Virtual | ✅ Native |
| Session recording | ❌ | ✅ |
| Language environments | ❌ | ✅ |
| Auto env switching | ❌ | ✅ |
| Export to GIF | ❌ | ✅ |
| Native scrollback | ❌ | ✅ |
| Modern protocols | ❌ | ✅ |

## 🤝 Contributing

Feel free to:
- Add new language templates
- Create more environment templates
- Improve recording features
- Add collaborative features (item 3)
- Implement smart routing (item 4)

## 📚 Resources

- Original article: https://bower.sh/you-might-not-need-tmux
- shpool: https://github.com/shell-pool/shpool
- direnv: https://direnv.net

---

**Philosophy**: Embrace native terminal features instead of abstracting them away. Make each tool do one thing well, then combine them for power.
