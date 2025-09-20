#!/bin/bash
# Install direnv integration for shpool

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}Installing direnv Integration for shpool${NC}"
echo "========================================"

# 1. Check and install direnv
echo -e "\n${YELLOW}Step 1: Checking direnv installation${NC}"

if ! command -v direnv &>/dev/null; then
    echo -e "${RED}direnv is not installed${NC}"
    echo ""
    echo "Please install direnv first:"
    echo ""
    echo "macOS:"
    echo "  brew install direnv"
    echo ""
    echo "Linux:"
    echo "  curl -sfL https://direnv.net/install.sh | bash"
    echo ""
    echo "After installation, add to your shell:"
    echo '  echo "eval \"\$(direnv hook bash)\"" >> ~/.bashrc'
    echo ""
    read -p "Press enter after installing direnv to continue..."
    
    if ! command -v direnv &>/dev/null; then
        echo -e "${RED}direnv still not found. Exiting.${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}✓ direnv is installed: $(direnv version)${NC}"

# 2. Check shell hook
echo -e "\n${YELLOW}Step 2: Checking shell integration${NC}"

if ! grep -q "direnv hook" ~/.bashrc 2>/dev/null && ! grep -q "direnv hook" ~/.zshrc 2>/dev/null; then
    echo "Adding direnv hook to shell..."
    
    # Detect shell
    if [ -n "$BASH_VERSION" ]; then
        echo 'eval "$(direnv hook bash)"' >> ~/.bashrc
        echo -e "${GREEN}✓ Added direnv hook to ~/.bashrc${NC}"
    elif [ -n "$ZSH_VERSION" ]; then
        echo 'eval "$(direnv hook zsh)"' >> ~/.zshrc
        echo -e "${GREEN}✓ Added direnv hook to ~/.zshrc${NC}"
    fi
else
    echo -e "${GREEN}✓ Shell integration already configured${NC}"
fi

# 3. Install shpool-direnv integration
echo -e "\n${YELLOW}Step 3: Installing shpool-direnv integration${NC}"

# Copy the main script
cp ../advanced-features/shpool-direnv.sh ~/.shpool-direnv.sh
chmod +x ~/.shpool-direnv.sh

# Add to bashrc
if ! grep -q "shpool-direnv.sh" ~/.bashrc; then
    cat >> ~/.bashrc << 'EOF'

# === direnv + shpool Integration ===
source ~/.shpool-direnv.sh 2>/dev/null || echo "direnv integration not loaded"

# Quick environment commands
alias se='smart_env'                    # Smart environment manager
alias envrc='smart_env edit'           # Edit .envrc
alias enva='direnv allow'              # Allow .envrc
alias envs='smart_env status'          # Check status
alias envt='env_template'              # Add templates

# Auto-create .envrc for new projects
auto_env_on_cd() {
    if [ ! -f .envrc ] && [ -f package.json -o -f requirements.txt -o -f Gemfile -o -f go.mod ]; then
        echo "💡 No .envrc found. Create one with: se setup"
    fi
}

# Add to cd command
cd() {
    builtin cd "$@" && auto_env_on_cd
}

# Export session name when using sp/ssh
sp_with_env() {
    local name=${1:-$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')}
    export SHPOOL_SESSION="$name"
    sp_original "$name"
}

# Override sp if not already done
if ! alias sp_original &>/dev/null; then
    alias sp_original=sp
    alias sp=sp_with_env
fi

EOF
    echo -e "${GREEN}✓ Added direnv integration to ~/.bashrc${NC}"
else
    echo -e "${GREEN}✓ Integration already in ~/.bashrc${NC}"
fi

# 4. Create global direnv config
echo -e "\n${YELLOW}Step 4: Setting up global direnv configuration${NC}"

mkdir -p ~/.config/direnv

if [ ! -f ~/.config/direnv/direnvrc ]; then
    # This will be created by the smart_env global command
    smart_env global 2>/dev/null || true
    echo -e "${GREEN}✓ Global direnv configuration created${NC}"
else
    echo -e "${GREEN}✓ Global configuration already exists${NC}"
fi

# 5. Create example templates directory
echo -e "\n${YELLOW}Step 5: Creating template directory${NC}"

mkdir -p ~/.shpool-direnv/templates

# Create a comprehensive template
cat > ~/.shpool-direnv/templates/full-stack.envrc << 'TEMPLATE'
# Full-stack application environment template
# Copy sections you need to your .envrc

# === Python/Django ===
layout python3
export DJANGO_SETTINGS_MODULE="${PROJECT_NAME}.settings.dev"
export DJANGO_SECRET_KEY="dev-secret-key-change-in-production"
export DJANGO_DEBUG=True

# === Node.js/React ===
use nvm 18.17.0
export NODE_ENV=development
export REACT_APP_API_URL="http://localhost:8000"

# === Database ===
export DATABASE_URL="postgresql://user:pass@localhost:5432/${PROJECT_NAME}_dev"
export REDIS_URL="redis://localhost:6379/0"

# === API Keys (use .envrc.local for real keys) ===
export STRIPE_PUBLIC_KEY="pk_test_..."
export AWS_PROFILE="${PROJECT_NAME}-dev"

# === Docker ===
export COMPOSE_PROJECT_NAME="${PROJECT_NAME}"
export DOCKER_BUILDKIT=1

# === Session-specific settings ===
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-frontend)
            export PORT=3000
            cd frontend/
            ;;
        *-backend)
            export PORT=8000
            cd backend/
            ;;
        *-worker)
            export WORKER_CONCURRENCY=4
            ;;
    esac
fi
TEMPLATE

echo -e "${GREEN}✓ Template directory created${NC}"

# 6. Create demo script
echo -e "\n${YELLOW}Step 6: Creating demo script${NC}"

cp ../demos-tutorials/direnv-demo.sh ~/.local/bin/direnv-demo
chmod +x ~/.local/bin/direnv-demo

echo -e "${GREEN}✓ Demo script installed${NC}"

# 7. Create quick reference
cat > ~/.shpool-direnv-quickref.txt << 'QUICKREF'
DIRENV + SHPOOL QUICK REFERENCE
==============================

## Quick Commands

se setup          # Setup direnv for current project
se edit          # Edit and reload .envrc
se status        # Check direnv status
envt <template>  # Add configuration template

## Creating Project Environments

1. Auto-detect and setup:
   cd myproject
   se setup

2. Manual setup:
   se create python .
   direnv allow

3. With template:
   envt api >> .envrc
   envt database >> .envrc
   direnv allow

## Session-Specific Configuration

In your .envrc:

```bash
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-main)
            export DEBUG=true
            ;;
        *-server)
            export PORT=8000
            ;;
        *-test)
            export DATABASE_URL="sqlite:///:memory:"
            ;;
    esac
fi
```

## Available Templates

envt api       # API server config
envt database  # Database settings
envt docker    # Docker/Compose
envt aws       # AWS configuration
envt testing   # Test environment

## Best Practices

1. Keep secrets in .envrc.local (git ignored)
2. Use session detection for different configs
3. Document environment variables in README
4. Use direnv stdlib functions (layout, use, etc)

## Troubleshooting

- Not loading? Run: direnv allow
- Check status: direnv status
- Reload: direnv reload
- Debug: export DIRENV_LOG_FORMAT="%s"

QUICKREF

echo -e "${GREEN}✓ Quick reference created${NC}"

# 8. Show summary
echo -e "\n${GREEN}=== Installation Complete! ===${NC}"
echo ""
echo -e "${BLUE}New commands available:${NC}"
echo "  • ${GREEN}se setup${NC}     - Setup direnv for a project"
echo "  • ${GREEN}se edit${NC}      - Edit .envrc file"
echo "  • ${GREEN}se status${NC}    - Check direnv status"
echo "  • ${GREEN}envt${NC}         - Add configuration templates"
echo ""
echo -e "${BLUE}Enhanced features:${NC}"
echo "  ✓ Automatic environment switching per session"
echo "  ✓ Project type detection"
echo "  ✓ Security through .envrc.local"
echo "  ✓ Template library"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Source your shell: ${GREEN}source ~/.bashrc${NC}"
echo "2. Try the demo: ${GREEN}direnv-demo${NC}"
echo "3. Set up a project: ${GREEN}cd myproject && se setup${NC}"
echo ""
echo "📚 Quick reference: ${GREEN}cat ~/.shpool-direnv-quickref.txt${NC}"

# Create marker file
touch ~/.shpool-direnv-installed
