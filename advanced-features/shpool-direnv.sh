#!/bin/bash
# direnv integration for shpool sessions
# Automatically loads environment variables and project settings per session

# Configuration
DIRENV_CONFIG_DIR="${HOME}/.config/direnv"
SHPOOL_DIRENV_DIR="${HOME}/.shpool-direnv"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
RED='\033[0;31m'
NC='\033[0m'

# Ensure directories exist
mkdir -p "$DIRENV_CONFIG_DIR"
mkdir -p "$SHPOOL_DIRENV_DIR"

# Check if direnv is installed
check_direnv() {
    if ! command -v direnv &>/dev/null; then
        echo -e "${RED}❌ direnv is not installed${NC}"
        echo ""
        echo "Install direnv first:"
        echo "  macOS:  brew install direnv"
        echo "  Linux:  curl -sfL https://direnv.net/install.sh | bash"
        echo ""
        echo "Then add to your shell:"
        echo '  echo "eval \"\$(direnv hook bash)\"" >> ~/.bashrc'
        return 1
    fi
    return 0
}

# Create .envrc template for a project
create_envrc_template() {
    local project_type=$1
    local project_path=${2:-.}
    
    echo -e "${BLUE}Creating .envrc for $project_type project${NC}"
    
    case $project_type in
        python)
            cat > "$project_path/.envrc" << 'ENVRC'
# Python project environment
# Automatically created by shpool-direnv

# Python version (customize as needed)
use python 3.11

# Virtual environment
layout python3
# Or if you prefer manual venv:
# source venv/bin/activate 2>/dev/null || source .venv/bin/activate 2>/dev/null

# Project-specific environment variables
export PROJECT_NAME=$(basename $PWD)
export PYTHONPATH="$PWD:$PYTHONPATH"
export FLASK_ENV=development
export DJANGO_SETTINGS_MODULE="${PROJECT_NAME}.settings.dev"

# Database URLs (examples)
# export DATABASE_URL="postgresql://user:pass@localhost:5432/${PROJECT_NAME}_dev"
# export REDIS_URL="redis://localhost:6379/0"

# API Keys (use .envrc.local for secrets)
# source_env_if_exists .envrc.local

# AWS/Cloud settings
# export AWS_PROFILE="${PROJECT_NAME}-dev"
# export AWS_DEFAULT_REGION="us-east-1"

# Custom commands
export PATH="$PWD/bin:$PATH"

# Session-specific settings
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-server)
            export PORT=8000
            export DEBUG=1
            ;;
        *-test)
            export TESTING=1
            export DATABASE_URL="sqlite:///:memory:"
            ;;
    esac
fi

# Show environment info
echo "🐍 Python environment loaded for ${PROJECT_NAME}"
echo "   Python: $(python --version 2>&1)"
echo "   Pip: $(pip --version 2>&1 | cut -d' ' -f2)"
[[ -n "$VIRTUAL_ENV" ]] && echo "   Venv: $VIRTUAL_ENV"
ENVRC
            ;;
            
        node)
            cat > "$project_path/.envrc" << 'ENVRC'
# Node.js project environment
# Automatically created by shpool-direnv

# Node version via nvm
use nvm 18.17.0
# Or specify from .nvmrc:
# use nvm

# Project info
export PROJECT_NAME=$(basename $PWD)
export NODE_ENV=${NODE_ENV:-development}

# Package manager
if [ -f "yarn.lock" ]; then
    export PKG_MANAGER="yarn"
elif [ -f "pnpm-lock.yaml" ]; then
    export PKG_MANAGER="pnpm"
else
    export PKG_MANAGER="npm"
fi

# API endpoints
# export API_URL="http://localhost:3001"
# export FRONTEND_URL="http://localhost:3000"

# Database
# export DATABASE_URL="postgresql://localhost:5432/${PROJECT_NAME}_dev"
# export MONGODB_URI="mongodb://localhost:27017/${PROJECT_NAME}"

# Redis/Cache
# export REDIS_URL="redis://localhost:6379"

# AWS/Cloud
# export AWS_PROFILE="${PROJECT_NAME}-dev"

# Add node_modules/.bin to PATH
PATH_add node_modules/.bin

# Session-specific settings
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-server)
            export PORT=${PORT:-3000}
            export DEBUG="app:*"
            ;;
        *-test)
            export NODE_ENV=test
            export CI=true
            ;;
    esac
fi

# Load local overrides
source_env_if_exists .envrc.local

# Show environment info
echo "📦 Node.js environment loaded for ${PROJECT_NAME}"
echo "   Node: $(node --version)"
echo "   Package Manager: $PKG_MANAGER $(${PKG_MANAGER} --version)"
ENVRC
            ;;
            
        ruby)
            cat > "$project_path/.envrc" << 'ENVRC'
# Ruby project environment
# Automatically created by shpool-direnv

# Ruby version
use rbenv 3.2.0
# Or use rvm:
# use rvm 3.2.0

# Bundler settings
export BUNDLE_PATH=vendor/bundle
export BUNDLE_BIN=.bundle/bin
PATH_add .bundle/bin

# Rails settings
export RAILS_ENV=${RAILS_ENV:-development}
export PROJECT_NAME=$(basename $PWD)

# Database
# export DATABASE_URL="postgresql://localhost:5432/${PROJECT_NAME}_dev"

# Redis
# export REDIS_URL="redis://localhost:6379"

# API Keys
# source_env_if_exists .envrc.local

# Session-specific
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-server)
            export PORT=3000
            export WEB_CONCURRENCY=2
            ;;
        *-console)
            export RAILS_LOG_TO_STDOUT=true
            ;;
    esac
fi

echo "💎 Ruby environment loaded for ${PROJECT_NAME}"
echo "   Ruby: $(ruby --version | cut -d' ' -f2)"
[[ -f Gemfile.lock ]] && echo "   Rails: $(grep -A1 "rails (" Gemfile.lock | tail -1 | tr -d ' ')"
ENVRC
            ;;
            
        go)
            cat > "$project_path/.envrc" << 'ENVRC'
# Go project environment
# Automatically created by shpool-direnv

# Go version
# use go 1.21

# Project settings
export PROJECT_NAME=$(basename $PWD)
export GOPATH="${GOPATH:-$HOME/go}"
export GO111MODULE=on
export GOPROXY="https://proxy.golang.org,direct"

# Add project bin to PATH
PATH_add bin
PATH_add $GOPATH/bin

# Database
# export DATABASE_URL="postgresql://localhost:5432/${PROJECT_NAME}_dev"

# API settings
# export API_PORT=8080
# export API_HOST=0.0.0.0

# Session-specific
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-run)
            export DEBUG=true
            export LOG_LEVEL=debug
            ;;
        *-test)
            export GOFLAGS="-v"
            ;;
    esac
fi

echo "🐹 Go environment loaded for ${PROJECT_NAME}"
go version
ENVRC
            ;;
            
        rust)
            cat > "$project_path/.envrc" << 'ENVRC'
# Rust project environment
# Automatically created by shpool-direnv

# Rust toolchain
# use rust stable
# Or specific version:
# use rust 1.73.0

# Project settings
export PROJECT_NAME=$(basename $PWD)
export RUST_BACKTRACE=1
export CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}"

# Add cargo bin to PATH
PATH_add $CARGO_HOME/bin
PATH_add target/debug
PATH_add target/release

# Database
# export DATABASE_URL="postgresql://localhost:5432/${PROJECT_NAME}_dev"

# Logging
# export RUST_LOG=debug

# Session-specific
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-cargo)
            export RUST_LOG="${PROJECT_NAME}=debug"
            ;;
        *-test)
            export RUST_TEST_THREADS=1
            export RUST_BACKTRACE=full
            ;;
    esac
fi

echo "🦀 Rust environment loaded for ${PROJECT_NAME}"
rustc --version
ENVRC
            ;;
            
        *)
            cat > "$project_path/.envrc" << 'ENVRC'
# Generic project environment
# Automatically created by shpool-direnv

# Project settings
export PROJECT_NAME=$(basename $PWD)
export ENV=${ENV:-development}

# Add local bin directories to PATH
PATH_add bin
PATH_add .bin
PATH_add scripts

# Common environment variables
# export DATABASE_URL=""
# export API_KEY=""
# export SECRET_KEY=""

# Load local secrets (not in git)
source_env_if_exists .envrc.local

# Session awareness
if [[ -n "$SHPOOL_SESSION" ]]; then
    echo "📁 Environment loaded for session: $SHPOOL_SESSION"
fi

echo "📂 Generic environment loaded for ${PROJECT_NAME}"
ENVRC
            ;;
    esac
    
    # Create .envrc.local template for secrets
    cat > "$project_path/.envrc.local.example" << 'LOCAL'
# Local environment overrides and secrets
# Copy this to .envrc.local and add your secrets
# DO NOT commit .envrc.local to git!

# API Keys
# export OPENAI_API_KEY="sk-..."
# export STRIPE_SECRET_KEY="sk_test_..."
# export GITHUB_TOKEN="ghp_..."

# Database credentials
# export DB_PASSWORD="secret"

# AWS credentials (if not using profiles)
# export AWS_ACCESS_KEY_ID=""
# export AWS_SECRET_ACCESS_KEY=""

# Other secrets
# export JWT_SECRET="your-secret-here"
# export ENCRYPTION_KEY="your-key-here"
LOCAL
    
    # Add to .gitignore
    if [ -f "$project_path/.gitignore" ]; then
        if ! grep -q ".envrc.local" "$project_path/.gitignore"; then
            echo -e "\n# direnv local overrides\n.envrc.local" >> "$project_path/.gitignore"
        fi
    fi
    
    echo -e "${GREEN}✅ Created .envrc for $project_type project${NC}"
    echo "   Edit $project_path/.envrc to customize"
    echo "   Copy .envrc.local.example to .envrc.local for secrets"
}

# Enhanced session creation with direnv
create_direnv_session() {
    local session_name=$1
    local project_path=${2:-$PWD}
    
    # Export session name for .envrc to detect
    export SHPOOL_SESSION=$session_name
    
    # Create session with environment
    ssh ${REMOTE_SERVER} "
        cd $project_path
        export SHPOOL_SESSION=$session_name
        shpool attach $session_name -c 'cd $project_path && direnv allow . && exec bash'
    "
}

# Setup direnv for existing shpool project
setup_project_direnv() {
    local project_path=${1:-.}
    local project_type=${2:-""}
    
    echo -e "${BLUE}Setting up direnv for project${NC}"
    
    # Auto-detect project type if not specified
    if [ -z "$project_type" ]; then
        if [ -f "$project_path/requirements.txt" ] || [ -f "$project_path/setup.py" ]; then
            project_type="python"
        elif [ -f "$project_path/package.json" ]; then
            project_type="node"
        elif [ -f "$project_path/Gemfile" ]; then
            project_type="ruby"
        elif [ -f "$project_path/go.mod" ]; then
            project_type="go"
        elif [ -f "$project_path/Cargo.toml" ]; then
            project_type="rust"
        else
            project_type="generic"
        fi
        echo -e "${GREEN}Detected project type: $project_type${NC}"
    fi
    
    # Create .envrc if it doesn't exist
    if [ ! -f "$project_path/.envrc" ]; then
        create_envrc_template "$project_type" "$project_path"
    else
        echo -e "${YELLOW}⚠️  .envrc already exists${NC}"
        echo "   Current .envrc:"
        head -5 "$project_path/.envrc"
        echo "   ..."
    fi
    
    # Allow direnv
    cd "$project_path"
    direnv allow .
    
    echo -e "${GREEN}✅ direnv setup complete!${NC}"
}

# Global direnv configuration
setup_global_direnv() {
    echo -e "${BLUE}Setting up global direnv configuration${NC}"
    
    # Create global direnv config
    cat > "$DIRENV_CONFIG_DIR/direnvrc" << 'DIRENVRC'
# Global direnv configuration for shpool integration

# Utility functions
source_env_if_exists() {
    [[ -f "$1" ]] && source "$1"
}

# Layout for Python with automatic venv
layout_python() {
    local python=${1:-python3}
    [[ $# -gt 0 ]] && shift
    local old_env="${VIRTUAL_ENV:-}"
    
    unset PYTHONHOME
    if [[ -d .venv ]]; then
        VIRTUAL_ENV="$PWD/.venv"
    else
        VIRTUAL_ENV="$PWD/venv"
    fi
    
    if [[ ! -d $VIRTUAL_ENV ]]; then
        log_status "Creating virtualenv in $VIRTUAL_ENV"
        $python -m venv "$VIRTUAL_ENV"
    fi
    
    export VIRTUAL_ENV
    PATH_add "$VIRTUAL_ENV/bin"
}

# Use specific tool versions
use_nvm() {
    local version=$1
    local nvm_dir="${NVM_DIR:-$HOME/.nvm}"
    
    if [[ -e $nvm_dir/nvm.sh ]]; then
        source "$nvm_dir/nvm.sh"
        nvm use "$version"
    fi
}

use_rbenv() {
    local version=$1
    if command -v rbenv >/dev/null; then
        rbenv local "$version"
    fi
}

use_pyenv() {
    local version=$1
    if command -v pyenv >/dev/null; then
        pyenv local "$version"
    fi
}

# Logging helpers
log_status() {
    echo -e "\033[0;32m▶ $1\033[0m"
}

log_error() {
    echo -e "\033[0;31m✗ $1\033[0m" >&2
}

# Session detection
detect_shpool_session() {
    if [[ -n "$SHPOOL_SESSION" ]]; then
        export SESSION_TYPE=$(echo "$SHPOOL_SESSION" | rev | cut -d'-' -f1 | rev)
        export PROJECT_PREFIX=$(echo "$SHPOOL_SESSION" | rev | cut -d'-' -f2- | rev)
        log_status "shpool session detected: $SHPOOL_SESSION (type: $SESSION_TYPE)"
    fi
}

# Auto-detect and load session-specific settings
detect_shpool_session
DIRENVRC
    
    echo -e "${GREEN}✅ Global direnv configuration created${NC}"
}

# Create session-aware wrapper
create_session_wrapper() {
    local wrapper_path="$HOME/.local/bin/spe"
    
    cat > "$wrapper_path" << 'WRAPPER'
#!/bin/bash
# Session-aware wrapper for shpool with direnv

session_name=$1
project_path=${2:-$PWD}

# Export session info for direnv
export SHPOOL_SESSION=$session_name

# Check if project has .envrc
if [ -f "$project_path/.envrc" ]; then
    echo "📁 Loading environment for $session_name"
    
    # SSH with environment
    ssh ${REMOTE_SERVER:-localhost} "
        cd $project_path
        export SHPOOL_SESSION=$session_name
        
        # Load direnv
        if command -v direnv &>/dev/null; then
            eval \"\$(direnv export bash)\"
        fi
        
        # Attach to shpool
        shpool attach $session_name
    "
else
    # Regular shpool attach
    ssh dev.$session_name
fi
WRAPPER
    
    chmod +x "$wrapper_path"
    echo -e "${GREEN}✅ Created session wrapper: spe${NC}"
}

# Integration with language templates
enhance_language_templates() {
    echo -e "${BLUE}Enhancing language templates with direnv${NC}"
    
    # Update the language session creation to include direnv
    cat >> ~/.bashrc << 'ENHANCED'

# Enhanced language sessions with direnv
lang_with_env() {
    local lang=$1
    local project=${2:-$(basename $PWD)}
    
    # First create the language sessions
    lang $lang $project
    
    # Then setup direnv for the project
    if [ -d "$HOME/projects/$project" ]; then
        setup_project_direnv "$HOME/projects/$project" $lang
    else
        setup_project_direnv "." $lang
    fi
}

# Override the original lang function
alias lang_original=lang
alias lang=lang_with_env

# Project creation with direnv
new_project_with_env() {
    local lang=$1
    local name=$2
    
    # Create the project
    new_project $lang $name
    
    # Setup direnv
    setup_project_direnv "$HOME/projects/$name" $lang
    
    echo ""
    echo "🎯 Project created with environment!"
    echo "   Directory: $HOME/projects/$name"
    echo "   Environment: .envrc configured"
    echo "   Connect: ssh dev.$name-main"
}

# Override original function
alias new_project_original=new_project
alias new_project=new_project_with_env
ENHANCED
}

# Smart environment loader
smart_env() {
    local action=$1
    shift
    
    case $action in
        setup)
            check_direnv || return 1
            setup_project_direnv "$@"
            ;;
        global)
            check_direnv || return 1
            setup_global_direnv
            ;;
        create)
            check_direnv || return 1
            create_envrc_template "$@"
            ;;
        reload)
            direnv reload
            ;;
        allow)
            direnv allow .
            ;;
        edit)
            ${EDITOR:-vim} .envrc
            direnv allow .
            ;;
        status)
            echo -e "${BLUE}direnv status:${NC}"
            if command -v direnv &>/dev/null; then
                echo "✅ direnv installed: $(direnv version)"
            else
                echo "❌ direnv not installed"
            fi
            
            if [ -f .envrc ]; then
                echo "✅ .envrc exists in current directory"
                echo "   Allowed: $(direnv status | grep -q "Found RC allowed" && echo "Yes" || echo "No")"
            else
                echo "❌ No .envrc in current directory"
            fi
            ;;
        *)
            echo -e "${BLUE}smart_env - direnv integration for shpool${NC}"
            echo ""
            echo "Usage: smart_env <command> [options]"
            echo ""
            echo "Commands:"
            echo "  setup [path] [type]  Setup direnv for project"
            echo "  global               Setup global direnv config"
            echo "  create <type> [path] Create .envrc template"
            echo "  reload               Reload current environment"
            echo "  allow                Allow current .envrc"
            echo "  edit                 Edit and allow .envrc"
            echo "  status               Show direnv status"
            echo ""
            echo "Project types: python, node, ruby, go, rust, generic"
            ;;
    esac
}

# Per-session environment files
create_session_env() {
    local session_name=$1
    local env_file="$SHPOOL_DIRENV_DIR/${session_name}.env"
    
    echo -e "${BLUE}Creating session-specific environment: $session_name${NC}"
    
    # Create session env file
    cat > "$env_file" << ENV
# Environment for session: $session_name
# Generated: $(date)

# Session info
export SHPOOL_SESSION="$session_name"
export SESSION_START_TIME="$(date +%s)"
export SESSION_ID="$(uuidgen 2>/dev/null || date +%s)"

# Session-specific paths
export SESSION_LOG_DIR="$HOME/.shpool-logs/$session_name"
export SESSION_TMP_DIR="/tmp/shpool-$session_name"

# Create directories
mkdir -p "\$SESSION_LOG_DIR"
mkdir -p "\$SESSION_TMP_DIR"

# Session type detection
case "$session_name" in
    *-main|*-dev)
        export SESSION_TYPE="development"
        export EDITOR="${EDITOR:-nvim}"
        ;;
    *-server|*-api)
        export SESSION_TYPE="server"
        export LOG_LEVEL="${LOG_LEVEL:-info}"
        ;;
    *-test)
        export SESSION_TYPE="test"
        export NODE_ENV="test"
        export RAILS_ENV="test"
        ;;
    *-repl|*-console)
        export SESSION_TYPE="interactive"
        ;;
    *-debug)
        export SESSION_TYPE="debug"
        export DEBUG=1
        export LOG_LEVEL="debug"
        ;;
esac

# Load project .envrc if exists
if [ -f .envrc ]; then
    source .envrc
fi

echo "🔧 Session environment loaded: $session_name"
echo "   Type: \$SESSION_TYPE"
echo "   ID: \$SESSION_ID"
ENV
    
    echo -e "${GREEN}✅ Created session environment file${NC}"
    echo "   File: $env_file"
}

# Quick environment templates
env_template() {
    local template=$1
    
    case $template in
        api)
            cat >> .envrc << 'TEMPLATE'

# API Configuration
export API_PORT=${API_PORT:-3000}
export API_HOST=${API_HOST:-0.0.0.0}
export API_VERSION="v1"
export RATE_LIMIT_REQUESTS=100
export RATE_LIMIT_WINDOW=900

# CORS settings
export CORS_ORIGIN="http://localhost:3001"
export CORS_CREDENTIALS=true
TEMPLATE
            ;;
            
        database)
            cat >> .envrc << 'TEMPLATE'

# Database Configuration
export DB_HOST=${DB_HOST:-localhost}
export DB_PORT=${DB_PORT:-5432}
export DB_NAME="${PROJECT_NAME}_dev"
export DB_USER="${DB_USER:-postgres}"
export DB_POOL_SIZE=10

# Connection string
export DATABASE_URL="${DB_TYPE:-postgresql}://${DB_USER}:${DB_PASS}@${DB_HOST}:${DB_PORT}/${DB_NAME}"
TEMPLATE
            ;;
            
        docker)
            cat >> .envrc << 'TEMPLATE'

# Docker Configuration
export COMPOSE_PROJECT_NAME="${PROJECT_NAME}"
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Container settings
export CONTAINER_PORT=8080
export HOST_PORT=8080
TEMPLATE
            ;;
            
        aws)
            cat >> .envrc << 'TEMPLATE'

# AWS Configuration
export AWS_PROFILE="${PROJECT_NAME}-dev"
export AWS_DEFAULT_REGION="us-east-1"
export AWS_SDK_LOAD_CONFIG=1

# S3 settings
export S3_BUCKET="${PROJECT_NAME}-dev"
export S3_REGION="us-east-1"
TEMPLATE
            ;;
            
        testing)
            cat >> .envrc << 'TEMPLATE'

# Testing Configuration
export TEST_ENV=true
export CI=${CI:-false}
export COVERAGE=true
export TEST_TIMEOUT=30000

# Test database
export TEST_DATABASE_URL="sqlite:///:memory:"
TEMPLATE
            ;;
            
        *)
            echo "Available templates:"
            echo "  api      - API server configuration"
            echo "  database - Database connection settings"
            echo "  docker   - Docker/Compose settings"
            echo "  aws      - AWS SDK configuration"
            echo "  testing  - Test environment settings"
            echo ""
            echo "Usage: env_template <template>"
            echo "Example: env_template api >> .envrc"
            ;;
    esac
}

# Install check
if ! check_direnv; then
    echo -e "${YELLOW}Install direnv to use these features${NC}"
else
    echo -e "${GREEN}✅ direnv integration loaded!${NC}"
    echo "Commands available:"
    echo "  smart_env      - Manage direnv integration"
    echo "  env_template   - Add configuration templates"
    
    # Setup global config if not exists
    if [ ! -f "$DIRENV_CONFIG_DIR/direnvrc" ]; then
        setup_global_direnv
    fi
fi

# Aliases
alias se='smart_env'
alias envrc='smart_env edit'
