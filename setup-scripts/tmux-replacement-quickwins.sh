#!/bin/bash
# Enhanced shpool functionality and quality-of-life improvements

set -euo pipefail

readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m'

log() { echo -e "${BLUE}[ENHANCE]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }

log "Installing shpool enhancements"
echo "=============================="

# Get shell RC file
get_shell_rc() {
    case "$(basename "$SHELL")" in
        bash) echo "$HOME/.bashrc" ;;
        zsh) echo "$HOME/.zshrc" ;;
        fish) echo "$HOME/.config/fish/config.fish" ;;
        *) echo "$HOME/.profile" ;;
    esac
}

SHELL_RC=$(get_shell_rc)
BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"

# Enhanced session management functions
log "Adding enhanced session functions..."
if ! grep -q "# Shpool Enhanced Functions" "$SHELL_RC" 2>/dev/null; then
    cat >> "$SHELL_RC" << 'EOF'

# Shpool Enhanced Functions

# Smart session picker with fzf
sps() {
    if ! command -v fzf &>/dev/null; then
        echo "fzf required: brew install fzf"
        return 1
    fi
    
    local session
    session=$(shpool list | tail -n +2 | awk '{print $1}' | \
        fzf --prompt="Select session: " \
            --height=15 \
            --layout=reverse \
            --border \
            --preview='echo "Session: {}" && echo "Status: Active"')
    
    [[ -n "$session" ]] && shpool attach "$session"
}

# Enhanced status with colors and formatting
spst() {
    echo -e "\e[1;34m=== SHPOOL SESSIONS ===\e[0m"
    shpool list | while IFS= read -r line; do
        if [[ "$line" =~ ^SESSION ]]; then
            echo -e "\e[1;37m$line\e[0m"
        else
            echo -e "\e[0;32m$line\e[0m"
        fi
    done
    echo ""
    echo -e "\e[1;33mSystem Load:\e[0m $(uptime | awk -F'load average:' '{print $2}')"
    if command -v free &>/dev/null; then
        echo -e "\e[1;33mMemory:\e[0m $(free -h | grep Mem | awk '{print $3"/"$2}')"
    fi
}

# Project workspace creator
workspace() {
    local project="${1:-$(basename "$PWD")}"
    local sessions=("main" "test" "logs" "server")
    
    echo "Creating workspace for: $project"
    for session in "${sessions[@]}"; do
        shpool attach "${project}-${session}" --create-if-not-exists --detach
        echo "  ✓ ${project}-${session}"
        sleep 0.1
    done
    
    echo "Workspace ready! Connecting to main session..."
    shpool attach "${project}-main"
}

# Session cleanup with safety checks
spclean() {
    echo "Inactive sessions (you can manually kill these):"
    shpool list | tail -n +2 | while read -r name status created rest; do
        if [[ "$status" == "detached" ]]; then
            echo "  $name (detached since $created)"
        fi
    done
    echo ""
    echo "Use 'spk <session-name>' to kill specific sessions"
}

# Git-aware session creator
spgit() {
    if ! git rev-parse --git-dir &>/dev/null; then
        echo "Not in a git repository"
        return 1
    fi
    
    local repo branch session
    repo=$(basename "$(git rev-parse --show-toplevel)")
    branch=$(git branch --show-current 2>/dev/null || echo "detached")
    session="${repo}-${branch//\//-}"
    
    echo "Creating git session: $session"
    shpool attach "$session" --create-if-not-exists
}

# Session with automatic directory navigation
spcd() {
    local session="${1:-$(basename "$PWD")}"
    local current_dir="$PWD"
    
    shpool attach "$session" --create-if-not-exists \
        --command "cd '$current_dir' && exec \$SHELL"
}

# Quick development sessions
spdev() {
    case "${1:-help}" in
        web)
            workspace "web-dev"
            ;;
        api)
            workspace "api-dev"
            ;;
        db)
            shpool attach database --create-if-not-exists
            ;;
        help|*)
            echo "Development session presets:"
            echo "  spdev web  - web development workspace"
            echo "  spdev api  - API development workspace"
            echo "  spdev db   - database session"
            ;;
    esac
}

# Session bookmarks
spbook() {
    local bookmarks_file="$HOME/.shpool-bookmarks"
    
    case "${1:-list}" in
        add)
            local name="$2"
            local pwd_session="${3:-$(basename "$PWD")}"
            [[ -n "$name" ]] && echo "$name:$pwd_session" >> "$bookmarks_file"
            ;;
        list)
            [[ -f "$bookmarks_file" ]] && cat "$bookmarks_file" || echo "No bookmarks"
            ;;
        go)
            local name="$2"
            if [[ -f "$bookmarks_file" ]] && grep -q "^$name:" "$bookmarks_file"; then
                local session=$(grep "^$name:" "$bookmarks_file" | head -1 | cut -d: -f2)
                shpool attach "$session" --create-if-not-exists
            else
                echo "Bookmark '$name' not found"
            fi
            ;;
        *)
            echo "Usage: spbook {add|list|go} [name] [session]"
            ;;
    esac
}
EOF
    success "Enhanced functions added"
else
    log "Enhanced functions already exist"
fi

# Create advanced helper scripts
log "Creating advanced helper scripts..."

# Session manager TUI
cat > "$BIN_DIR/sp-tui" << 'EOF'
#!/bin/bash
# Text-based UI for session management

show_menu() {
    clear
    echo "╔══════════════════════════════════════╗"
    echo "║         Shpool Session Manager       ║"
    echo "╠══════════════════════════════════════╣"
    echo "║ 1. List sessions                     ║"
    echo "║ 2. Create new session                ║"
    echo "║ 3. Attach to session                ║"
    echo "║ 4. Kill session                     ║"
    echo "║ 5. Create workspace                 ║"
    echo "║ 6. Session status                   ║"
    echo "║ 7. Exit                             ║"
    echo "╚══════════════════════════════════════╝"
    echo
}

while true; do
    show_menu
    read -p "Select option [1-7]: " choice
    
    case $choice in
        1)
            echo
            shpool list
            read -p "Press Enter to continue..."
            ;;
        2)
            read -p "Session name: " name
            [[ -n "$name" ]] && shpool attach "$name" --create-if-not-exists
            ;;
        3)
            echo
            shpool list | tail -n +2 | awk '{print $1}'
            read -p "Session to attach: " session
            [[ -n "$session" ]] && shpool attach "$session"
            ;;
        4)
            echo
            shpool list | tail -n +2 | awk '{print $1}'
            read -p "Session to kill: " session
            [[ -n "$session" ]] && shpool kill "$session"
            ;;
        5)
            read -p "Workspace name: " workspace
            [[ -n "$workspace" ]] && workspace "$workspace"
            ;;
        6)
            echo
            spst
            read -p "Press Enter to continue..."
            ;;
        7)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid option"
            sleep 1
            ;;
    esac
done
EOF
chmod +x "$BIN_DIR/sp-tui"

# Language-specific session creator
cat > "$BIN_DIR/sp-lang" << 'EOF'
#!/bin/bash
# Language-specific development sessions

detect_language() {
    [[ -f package.json ]] && echo "javascript" && return
    [[ -f requirements.txt || -f pyproject.toml || -f setup.py ]] && echo "python" && return
    [[ -f Gemfile || -f *.gemspec ]] && echo "ruby" && return
    [[ -f go.mod || -f *.go ]] && echo "go" && return
    [[ -f Cargo.toml || -f *.rs ]] && echo "rust" && return
    [[ -f pom.xml || -f build.gradle || -f *.java ]] && echo "java" && return
    [[ -f composer.json || -f *.php ]] && echo "php" && return
    echo "generic"
}

create_language_workspace() {
    local lang="${1:-$(detect_language)}"
    local project="${2:-$(basename "$PWD")}"
    
    echo "Creating $lang development workspace for $project"
    
    case "$lang" in
        javascript|node)
            shpool attach "${project}-main" --create-if-not-exists --detach
            shpool attach "${project}-server" --create-if-not-exists --detach
            shpool attach "${project}-test" --create-if-not-exists --detach
            echo "JavaScript workspace ready: main, server, test"
            ;;
        python)
            shpool attach "${project}-main" --create-if-not-exists --detach
            shpool attach "${project}-repl" --create-if-not-exists --detach
            shpool attach "${project}-test" --create-if-not-exists --detach
            echo "Python workspace ready: main, repl, test"
            ;;
        go)
            shpool attach "${project}-main" --create-if-not-exists --detach
            shpool attach "${project}-build" --create-if-not-exists --detach
            shpool attach "${project}-test" --create-if-not-exists --detach
            echo "Go workspace ready: main, build, test"
            ;;
        rust)
            shpool attach "${project}-main" --create-if-not-exists --detach
            shpool attach "${project}-cargo" --create-if-not-exists --detach
            shpool attach "${project}-test" --create-if-not-exists --detach
            echo "Rust workspace ready: main, cargo, test"
            ;;
        *)
            shpool attach "${project}-main" --create-if-not-exists --detach
            shpool attach "${project}-build" --create-if-not-exists --detach
            echo "Generic workspace ready: main, build"
            ;;
    esac
    
    shpool attach "${project}-main"
}

case "${1:-auto}" in
    auto) create_language_workspace ;;
    list) echo "Supported: javascript, python, ruby, go, rust, java, php" ;;
    *) create_language_workspace "$1" "$2" ;;
esac
EOF
chmod +x "$BIN_DIR/sp-lang"

# Session recording (simple version)
cat > "$BIN_DIR/sp-record" << 'EOF'
#!/bin/bash
# Session recording with script command

RECORD_DIR="$HOME/.shpool-recordings"
mkdir -p "$RECORD_DIR"

case "${1:-help}" in
    start)
        local session="${2:-$(date +%Y%m%d-%H%M%S)}"
        local record_file="$RECORD_DIR/${session}.typescript"
        echo "Recording session: $session"
        script "$record_file"
        ;;
    list)
        echo "Recorded sessions:"
        ls -1 "$RECORD_DIR"/*.typescript 2>/dev/null | xargs -I {} basename {} .typescript || echo "No recordings"
        ;;
    play)
        local session="$2"
        [[ -n "$session" ]] && cat "$RECORD_DIR/${session}.typescript" || echo "Usage: sp-record play <session>"
        ;;
    help|*)
        echo "Session recording:"
        echo "  sp-record start [name] - start recording"
        echo "  sp-record list         - list recordings"  
        echo "  sp-record play <name>  - replay recording"
        ;;
esac
EOF
chmod +x "$BIN_DIR/sp-record"

# Configuration manager
cat > "$BIN_DIR/sp-config" << 'EOF'
#!/bin/bash
# Shpool configuration manager

CONFIG_DIR="$HOME/.config/shpool"
CONFIG_FILE="$CONFIG_DIR/config.toml"

case "${1:-show}" in
    show)
        [[ -f "$CONFIG_FILE" ]] && cat "$CONFIG_FILE" || echo "No config file found"
        ;;
    edit)
        ${EDITOR:-nano} "$CONFIG_FILE"
        ;;
    reset)
        mkdir -p "$CONFIG_DIR"
        cat > "$CONFIG_FILE" << 'TOML'
[sessions]
default_shell = "bash"
cleanup_on_exit = true

[keybindings]
detach = "Ctrl+b d"

[appearance]
status_format = "session: %s"
TOML
        echo "Config reset to defaults"
        ;;
    *)
        echo "Config management:"
        echo "  sp-config show  - show current config"
        echo "  sp-config edit  - edit config"
        echo "  sp-config reset - reset to defaults"
        ;;
esac
EOF
chmod +x "$BIN_DIR/sp-config"

# Create VSCode integration
log "Setting up VSCode integration..."
mkdir -p "$HOME/.vscode"
cat > "$HOME/.vscode/sp-integration.json" << 'EOF'
{
    "terminal.integrated.profiles.osx": {
        "Shpool Main": {
            "path": "shpool",
            "args": ["attach", "main", "--create-if-not-exists"]
        },
        "Shpool Dev": {
            "path": "shpool", 
            "args": ["attach", "dev", "--create-if-not-exists"]
        }
    },
    "tasks.version": "2.0.0",
    "tasks.tasks": [
        {
            "label": "Shpool: New Session",
            "type": "shell",
            "command": "shpool",
            "args": ["attach", "${input:sessionName}", "--create-if-not-exists"],
            "group": "build"
        }
    ],
    "inputs": [
        {
            "id": "sessionName",
            "description": "Session name",
            "default": "main",
            "type": "promptString"
        }
    ]
}
EOF

# Tool recommendations
log "Checking recommended tools..."
tools=(
    "fzf:Interactive fuzzy finder"
    "htop:Process monitor"
    "bat:Better cat with syntax highlighting"
    "fd:Fast find alternative"
    "ripgrep:Fast text search"
    "tmux:For comparison/compatibility"
)

for tool_info in "${tools[@]}"; do
    tool="${tool_info%:*}"
    desc="${tool_info#*:}"
    
    if command -v "$tool" &>/dev/null; then
        echo "✓ $tool ($desc)"
    else
        echo "○ $tool ($desc) - install with: brew install $tool"
    fi
done

success "Enhancement installation complete!"
echo ""
echo "New commands available:"
echo "  sps         - Interactive session picker"
echo "  spst        - Enhanced status display"
echo "  workspace   - Create project workspace"
echo "  spgit       - Git-aware sessions"
echo "  spdev       - Development presets"
echo "  sp-tui      - Text UI for session management"
echo "  sp-lang     - Language-specific workspaces"
echo "  sp-record   - Session recording"
echo "  sp-config   - Configuration management"
echo ""
echo "Try: sp-tui for an interactive experience!"
