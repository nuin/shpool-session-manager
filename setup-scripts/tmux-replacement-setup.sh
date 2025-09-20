#!/bin/bash
# Local shpool setup - no remote dependencies

set -euo pipefail

readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

log() { echo -e "${GREEN}[SETUP]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }

log "Local shpool session manager setup"
echo "=================================="

# Check if shpool is available
if ! command -v shpool &>/dev/null; then
    error "shpool not found. Run the main installer first: ./install.sh"
    exit 1
fi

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

# Basic aliases and functions
log "Adding shpool aliases..."
if ! grep -q "# Shpool local aliases" "$SHELL_RC" 2>/dev/null; then
    cat >> "$SHELL_RC" << 'EOF'

# Shpool local aliases
alias sp='shpool attach --create-if-not-exists'
alias spl='shpool list'
alias spk='shpool kill'
alias spd='shpool detach'

# Project session shortcuts
alias dev='sp dev'
alias work='sp work' 
alias test='sp test'

# Quick workspace creator
workspace() {
    local name="${1:-$(basename "$PWD")}"
    shpool attach "${name}-main" --create-if-not-exists --detach
    shpool attach "${name}-test" --create-if-not-exists --detach
    shpool attach "${name}-logs" --create-if-not-exists --detach
    echo "Workspace created: ${name}-{main,test,logs}"
    shpool attach "${name}-main"
}
EOF
    log "Aliases added to $SHELL_RC"
else
    warn "Aliases already exist in $SHELL_RC"
fi

# Create a simple config
log "Creating shpool config..."
mkdir -p "$HOME/.config/shpool"
cat > "$HOME/.config/shpool/config.toml" << 'EOF'
[sessions]
default_shell = "bash"
cleanup_on_exit = true

[keybindings]
detach = "Ctrl+b d"
EOF

# Create desktop launcher for macOS
if [[ "$(uname -s)" == "Darwin" ]]; then
    log "Creating macOS launcher..."
    cat > "$HOME/Applications/Shpool Manager.app/Contents/MacOS/shpool-launcher" << 'EOF'
#!/bin/bash
osascript -e 'tell application "Terminal" to do script "shpool list && echo \"\" && echo \"Commands: sp <name>, spl, spk <name>\""'
EOF
    chmod +x "$HOME/Applications/Shpool Manager.app/Contents/MacOS/shpool-launcher"
fi

# Create useful helper scripts
log "Creating helper scripts..."
mkdir -p "$HOME/.local/bin"

cat > "$HOME/.local/bin/sp-quick" << 'EOF'
#!/bin/bash
# Quick session creator with common presets

case "${1:-}" in
    dev) shpool attach dev-main --create-if-not-exists ;;
    web) shpool attach web-server --create-if-not-exists ;;
    api) shpool attach api-dev --create-if-not-exists ;;
    db) shpool attach database --create-if-not-exists ;;
    *)
        echo "Quick sessions:"
        echo "  sp-quick dev  - development session"
        echo "  sp-quick web  - web development"
        echo "  sp-quick api  - API development"
        echo "  sp-quick db   - database session"
        ;;
esac
EOF
chmod +x "$HOME/.local/bin/sp-quick"

# Git integration
log "Setting up git integration..."
cat > "$HOME/.local/bin/sp-git" << 'EOF'
#!/bin/bash
# Git branch-based sessions

if ! git rev-parse --git-dir &>/dev/null; then
    echo "Not in a git repository"
    exit 1
fi

branch=$(git branch --show-current 2>/dev/null || echo "detached")
repo=$(basename "$(git rev-parse --show-toplevel)")
session="${repo}-${branch}"

echo "Creating session for: $repo on branch $branch"
shpool attach "$session" --create-if-not-exists
EOF
chmod +x "$HOME/.local/bin/sp-git"

# Status dashboard
cat > "$HOME/.local/bin/sp-status" << 'EOF'
#!/bin/bash
# Session status dashboard

echo "=== Shpool Session Status ==="
shpool list
echo ""
echo "System Load: $(uptime | awk -F'load average:' '{print $2}')"
echo "Memory: $(free -h 2>/dev/null | grep Mem | awk '{print $3"/"$2}' || echo 'N/A')"
echo ""
echo "Quick commands:"
echo "  sp <name> - attach/create session"
echo "  workspace <name> - create project workspace"
echo "  sp-git - git branch session"
EOF
chmod +x "$HOME/.local/bin/sp-status"

# Tmux compatibility wrapper
log "Creating tmux compatibility layer..."
cat > "$HOME/.local/bin/tmux" << 'EOF'
#!/bin/bash
# Tmux compatibility wrapper for shpool

case "${1:-}" in
    new-session|new)
        shpool attach "${2:-default}" --create-if-not-exists
        ;;
    list-sessions|ls)
        shpool list
        ;;
    attach-session|attach)
        shpool attach "${2:-default}"
        ;;
    kill-session)
        shpool kill "${2:-default}"
        ;;
    detach)
        shpool detach
        ;;
    *)
        echo "Tmux compatibility wrapper for shpool"
        echo "Supported commands:"
        echo "  tmux new [-s session-name]"
        echo "  tmux ls"
        echo "  tmux attach [-t session-name]"
        echo "  tmux kill-session [-t session-name]"
        echo "  tmux detach"
        ;;
esac
EOF
chmod +x "$HOME/.local/bin/tmux"

log "Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Restart shell: source $SHELL_RC"
echo "  2. Create session: sp mysession"
echo "  3. Check status: sp-status"
echo "  4. Git session: sp-git"
echo ""
echo "All sessions are local - no remote server needed!"
