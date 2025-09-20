#!/bin/bash
# shpool tmux replacement installer - Complete rewrite for reliability

set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Colors
readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

# Configuration
readonly SHPOOL_DIR="$HOME/.shpool"
readonly CONFIG_DIR="$HOME/.config/shpool"
readonly BIN_DIR="$HOME/.local/bin"

# Logging
log() { echo -e "${BLUE}[INFO]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }

banner() {
    echo -e "${BLUE}╔══════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║          Modern shpool Session Manager           ║${NC}"
    echo -e "${BLUE}║              Tmux Replacement Suite              ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Prerequisites check
check_prerequisites() {
    log "Checking prerequisites..."
    
    local missing=()
    
    # Check for required commands
    for cmd in curl git; do
        if ! command -v "$cmd" &>/dev/null; then
            missing+=("$cmd")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        error "Missing required tools: ${missing[*]}"
        echo "Install them with your package manager:"
        echo "  macOS: brew install ${missing[*]}"
        echo "  Ubuntu/Debian: sudo apt install ${missing[*]}"
        exit 1
    fi
    
    # Check shell
    if [[ -z "${SHELL:-}" ]]; then
        error "SHELL environment variable not set"
        exit 1
    fi
    
    success "Prerequisites check passed"
}

# Install shpool if not present
install_shpool() {
    if command -v shpool &>/dev/null; then
        log "shpool already installed: $(shpool --version 2>/dev/null || echo 'unknown version')"
        return
    fi
    
    log "Installing shpool..."
    
    # Create directories
    mkdir -p "$BIN_DIR"
    
    # Detect architecture
    local arch
    case "$(uname -m)" in
        x86_64) arch="x86_64" ;;
        arm64|aarch64) arch="aarch64" ;;
        *) error "Unsupported architecture: $(uname -m)"; exit 1 ;;
    esac
    
    local os
    case "$(uname -s)" in
        Darwin) os="apple-darwin" ;;
        Linux) os="unknown-linux-gnu" ;;
        *) error "Unsupported OS: $(uname -s)"; exit 1 ;;
    esac
    
    # Download latest release
    local release_url="https://api.github.com/repos/shell-pool/shpool/releases/latest"
    local download_url
    
    download_url=$(curl -s "$release_url" | \
        grep "browser_download_url.*${arch}.*${os}" | \
        cut -d '"' -f 4 | head -1)
    
    if [[ -z "$download_url" ]]; then
        warn "No pre-built binary found, trying cargo install..."
        if command -v cargo &>/dev/null; then
            cargo install shpool
        else
            error "Neither pre-built binary nor cargo available"
            echo "Please install Rust and run: cargo install shpool"
            exit 1
        fi
    else
        log "Downloading from: $download_url"
        local temp_file
        temp_file=$(mktemp)
        
        if curl -L "$download_url" -o "$temp_file"; then
            # Extract if it's a tar.gz
            if [[ "$download_url" == *.tar.gz ]]; then
                tar -xzf "$temp_file" -C "$BIN_DIR" --strip-components=1 shpool
            else
                mv "$temp_file" "$BIN_DIR/shpool"
            fi
            chmod +x "$BIN_DIR/shpool"
        else
            error "Failed to download shpool"
            exit 1
        fi
    fi
    
    # Verify installation
    if "$BIN_DIR/shpool" --version &>/dev/null; then
        success "shpool installed successfully"
    else
        error "shpool installation verification failed"
        exit 1
    fi
}

# Setup shell integration
setup_shell_integration() {
    log "Setting up shell integration..."
    
    local shell_name
    shell_name=$(basename "$SHELL")
    local rc_file
    
    case "$shell_name" in
        bash) rc_file="$HOME/.bashrc" ;;
        zsh) rc_file="$HOME/.zshrc" ;;
        fish) rc_file="$HOME/.config/fish/config.fish" ;;
        *) error "Unsupported shell: $shell_name"; exit 1 ;;
    esac
    
    # Backup existing file
    if [[ -f "$rc_file" ]]; then
        cp "$rc_file" "${rc_file}.backup.$(date +%s)"
    fi
    
    # Add shpool integration
    cat >> "$rc_file" << 'EOF'

# === Shpool Session Manager ===
export PATH="$HOME/.local/bin:$PATH"

# Core session management
sp() {
    local name="${1:-$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')}"
    shpool attach "$name" --create-if-not-exists
}

spl() { shpool list; }
spk() { 
    [[ -n "$1" ]] && shpool kill "$1" || echo "Usage: spk <session-name>"
}

# Interactive session picker (requires fzf)
sps() {
    if ! command -v fzf &>/dev/null; then
        echo "fzf required: brew install fzf"
        return 1
    fi
    local session
    session=$(shpool list | tail -n +2 | awk '{print $1}' | fzf --height=10 --layout=reverse)
    [[ -n "$session" ]] && shpool attach "$session"
}

# Session status
spst() {
    printf "%-20s %-10s %-15s\n" "SESSION" "STATUS" "CREATED"
    shpool list | tail -n +2 | while read -r name status created rest; do
        printf "%-20s %-10s %-15s\n" "$name" "$status" "$created"
    done
}

alias sph='echo "sp [name] - attach/create session
spl - list sessions  
spk <name> - kill session
sps - interactive picker
spst - status table"'
EOF
    
    success "Shell integration added to $rc_file"
}

# Setup development helpers
setup_dev_helpers() {
    log "Setting up development helpers..."
    
    mkdir -p "$CONFIG_DIR"
    
    # Language detection helper
    cat > "$BIN_DIR/sp-lang" << 'EOF'
#!/bin/bash
# Language-specific session creator

detect_language() {
    [[ -f package.json ]] && echo "node" && return
    [[ -f requirements.txt || -f pyproject.toml ]] && echo "python" && return
    [[ -f Gemfile ]] && echo "ruby" && return
    [[ -f go.mod ]] && echo "go" && return
    [[ -f Cargo.toml ]] && echo "rust" && return
    [[ -f composer.json ]] && echo "php" && return
    echo "generic"
}

create_language_session() {
    local lang="${1:-$(detect_language)}"
    local project="${2:-$(basename "$PWD")}"
    
    case "$lang" in
        node)
            shpool attach "${project}-main" --create-if-not-exists
            shpool attach "${project}-server" --create-if-not-exists
            ;;
        python)
            shpool attach "${project}-main" --create-if-not-exists
            shpool attach "${project}-repl" --create-if-not-exists
            ;;
        *)
            shpool attach "${project}-main" --create-if-not-exists
            ;;
    esac
    
    echo "Created $lang development environment for $project"
}

[[ "${BASH_SOURCE[0]}" == "${0}" ]] && create_language_session "$@"
EOF
    chmod +x "$BIN_DIR/sp-lang"
    
    # Project workspace helper
    cat > "$BIN_DIR/sp-workspace" << 'EOF'
#!/bin/bash
# Multi-session workspace creator

create_workspace() {
    local project="${1:-$(basename "$PWD")}"
    local sessions=("main" "server" "logs" "git")
    
    for session in "${sessions[@]}"; do
        echo "Creating session: ${project}-${session}"
        shpool attach "${project}-${session}" --create-if-not-exists --detach
        sleep 0.2
    done
    
    # Attach to main session
    shpool attach "${project}-main"
}

[[ "${BASH_SOURCE[0]}" == "${0}" ]] && create_workspace "$@"
EOF
    chmod +x "$BIN_DIR/sp-workspace"
    
    success "Development helpers installed"
}

# Setup optional features
setup_optional_features() {
    log "Setting up optional features..."
    
    # Check for optional tools
    local tools=("fzf:interactive session picker" "tmux:legacy compatibility" "htop:process monitoring")
    
    for tool_desc in "${tools[@]}"; do
        local tool="${tool_desc%:*}"
        local desc="${tool_desc#*:}"
        
        if command -v "$tool" &>/dev/null; then
            success "$tool available ($desc)"
        else
            warn "$tool not found ($desc)"
        fi
    done
    
    # Create desktop launcher (macOS)
    if [[ "$(uname -s)" == "Darwin" ]]; then
        cat > "$HOME/Desktop/Shpool Sessions.command" << 'EOF'
#!/bin/bash
cd "$HOME"
shpool list
echo ""
echo "Available commands:"
echo "  sp [name] - Create/attach session"
echo "  spl - List sessions"
echo "  spk <name> - Kill session"
echo ""
read -p "Press Enter to continue..."
EOF
        chmod +x "$HOME/Desktop/Shpool Sessions.command"
    fi
}

# Verify installation
verify_installation() {
    log "Verifying installation..."
    
    local checks=()
    
    # Check shpool
    if command -v shpool &>/dev/null; then
        checks+=("✓ shpool binary")
    else
        checks+=("✗ shpool binary")
    fi
    
    # Check shell integration
    if grep -q "Shpool Session Manager" "$HOME/.bashrc" 2>/dev/null || \
       grep -q "Shpool Session Manager" "$HOME/.zshrc" 2>/dev/null; then
        checks+=("✓ shell integration")
    else
        checks+=("✗ shell integration")
    fi
    
    # Check helpers
    if [[ -x "$BIN_DIR/sp-lang" ]]; then
        checks+=("✓ development helpers")
    else
        checks+=("✗ development helpers")
    fi
    
    echo ""
    echo "Installation verification:"
    printf '%s\n' "${checks[@]}"
    echo ""
}

# Main installation flow
main() {
    banner
    
    case "${1:-interactive}" in
        --minimal)
            check_prerequisites
            install_shpool
            setup_shell_integration
            ;;
        --full)
            check_prerequisites
            install_shpool
            setup_shell_integration
            setup_dev_helpers
            setup_optional_features
            ;;
        interactive|*)
            echo "Installation options:"
            echo "  1) Minimal (shpool + basic shell integration)"
            echo "  2) Full (everything included)"
            echo "  3) Exit"
            echo ""
            read -p "Choice [1-3]: " choice
            
            case "$choice" in
                1)
                    check_prerequisites
                    install_shpool
                    setup_shell_integration
                    ;;
                2)
                    check_prerequisites
                    install_shpool
                    setup_shell_integration
                    setup_dev_helpers
                    setup_optional_features
                    ;;
                3) exit 0 ;;
                *) error "Invalid choice"; exit 1 ;;
            esac
            ;;
    esac
    
    verify_installation
    
    success "Installation complete!"
    echo ""
    echo "Next steps:"
    echo "  1. Restart your shell or run: source ~/.bashrc"
    echo "  2. Create your first session: sp mysession"
    echo "  3. List sessions: spl"
    echo "  4. Get help: sph"
    echo ""
    echo "Optional tools to install:"
    echo "  - fzf: brew install fzf (interactive session picker)"
    echo "  - htop: brew install htop (process monitoring)"
}

# Run main function with all arguments
main "$@"
