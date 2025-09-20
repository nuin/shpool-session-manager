# direnv Integration for shpool

Automatic environment management for shpool sessions - each session gets its own configuration automatically!

## 🎯 What This Does

The direnv integration provides:
- **Automatic environment switching** when entering sessions
- **Session-specific configuration** (different settings for dev/test/prod)
- **Security** through separated secret management
- **Project templates** for common configurations
- **Language-aware** setup that works with existing shpool language templates

## 🚀 Quick Start

### Install
```bash
chmod +x /Users/nuin/Projects/install-direnv-integration.sh
./install-direnv-integration.sh
source ~/.bashrc
```

### Try the Demo
```bash
direnv-demo  # Interactive demonstration
```

### Setup a Project
```bash
cd myproject
se setup     # Auto-detects project type and creates .envrc
```

## 📋 How It Works

### Session Detection

When you connect to a shpool session, direnv automatically loads different configurations based on the session name:

```bash
ssh dev.myapp-main    # Gets development settings
ssh dev.myapp-server  # Gets server settings  
ssh dev.myapp-test    # Gets test settings
```

### Example .envrc

```bash
# Base configuration
export PROJECT_NAME="myapp"
export DATABASE_URL="postgresql://localhost/myapp_dev"

# Session-specific settings
if [[ -n "$SHPOOL_SESSION" ]]; then
    case "$SHPOOL_SESSION" in
        *-main)
            export DEBUG=true
            export LOG_LEVEL=debug
            ;;
        *-server)
            export PORT=8000
            export WORKERS=4
            ;;
        *-test)
            export TESTING=1
            export DATABASE_URL="sqlite:///:memory:"
            ;;
    esac
fi

# Load secrets (not in git)
source_env_if_exists .envrc.local
```

## 🛠️ Commands

### Core Commands
```bash
se setup [type]    # Setup direnv for project (auto-detects type)
se edit           # Edit and reload .envrc
se status         # Check direnv status
se global         # Setup global direnv configuration
```

### Template Commands
```bash
envt api          # Add API configuration template
envt database     # Add database configuration
envt docker       # Add Docker configuration
envt aws          # Add AWS configuration
envt testing      # Add test environment configuration
```

### Shortcuts
```bash
envrc            # Edit .envrc (alias for: se edit)
enva             # Allow .envrc (alias for: direnv allow)
envs             # Show status (alias for: se status)
```

## 🔧 Configuration Templates

### Python Project
```bash
cd my-python-project
se setup python  # or just 'se setup' if requirements.txt exists
```

Creates:
- Python virtual environment setup
- Flask/Django detection
- Session-specific ports and debug settings

### Node.js Project
```bash
cd my-node-project
se setup node   # or just 'se setup' if package.json exists
```

Creates:
- Node version management (nvm)
- Package manager detection (npm/yarn/pnpm)
- Dev server configuration

### Custom Configuration
```bash
# Start with base
se setup generic

# Add specific configs
envt api >> .envrc
envt database >> .envrc
envt docker >> .envrc

# Allow the configuration
direnv allow
```

## 🔐 Security Best Practices

### Separate Secrets
Never commit secrets to git. Use `.envrc.local`:

**.envrc** (committed to git):
```bash
# Public configuration
export API_PORT=3000
export LOG_LEVEL=info

# Load secrets
source_env_if_exists .envrc.local
```

**.envrc.local** (git ignored):
```bash
# Secret values
export DATABASE_PASSWORD="actual-password"
export API_KEY="sk-real-api-key"
export JWT_SECRET="your-secret-here"
```

### Git Integration
The installer automatically:
- Creates `.envrc.local.example` as a template
- Adds `.envrc.local` to `.gitignore`
- Provides secure defaults

## 🎨 Real-World Examples

### Multi-Service Project
```bash
# Frontend sessions get React settings
*-frontend)
    export PORT=3000
    export REACT_APP_API_URL="http://localhost:8000"
    cd frontend/
    ;;

# Backend sessions get API settings  
*-backend)
    export PORT=8000
    export DATABASE_URL="postgresql://localhost/app"
    cd backend/
    ;;

# Worker sessions get job settings
*-worker)
    export WORKER_CONCURRENCY=4
    export QUEUE_URL="redis://localhost:6379"
    ;;
```

### Development vs Production
```bash
case "$SHPOOL_SESSION" in
    *-dev|*-main)
        export ENV=development
        export DEBUG=true
        export DATABASE_URL="postgresql://localhost/app_dev"
        ;;
    *-staging)
        export ENV=staging
        export DEBUG=false
        export DATABASE_URL="$STAGING_DATABASE_URL"
        ;;
    *-prod)
        export ENV=production
        export DEBUG=false
        export DATABASE_URL="$PROD_DATABASE_URL"
        ;;
esac
```

## 🔄 Integration with Language Templates

The direnv integration enhances the language templates:

```bash
# Create Python project with environment management
lang python myapp

# Each session automatically gets appropriate environment:
# myapp-main:   Development settings, debug enabled
# myapp-repl:   Interactive settings, test database
# myapp-server: Server settings, production-like config
```

## 📊 Environment Debugging

### Check Current Environment
```bash
# In any session
se status          # direnv status
env | grep PROJECT  # Project variables
./show_env.py      # If created by demo
```

### Compare Across Sessions
The demo creates a comparison script:
```bash
./compare_sessions.sh

Variable         main        server      test        debug
------------------------------------------------------------
FLASK_ENV        development development testing     development
PORT             5000        8000        5000        5000
DEBUG            true        false       false       true
DATABASE_URL     dev.db      dev.db      :memory:    dev.db
LOG_LEVEL        debug       info        error       debug
```

## 🚨 Troubleshooting

### Environment Not Loading
```bash
direnv allow              # Allow current .envrc
direnv reload            # Force reload
echo $DIRENV_DIFF        # Check what changed
```

### Debug Mode
```bash
export DIRENV_LOG_FORMAT="%s"  # Enable debug logging
direnv reload
```

### Common Issues

**Issue**: "direnv: error .envrc is blocked"
```bash
direnv allow
```

**Issue**: Variables not updating
```bash
direnv reload
# or
cd . # Re-enter directory
```

**Issue**: Session name not detected
```bash
echo $SHPOOL_SESSION  # Should show session name
# Make sure you're in a shpool session
```

## 🎯 Advanced Usage

### Custom Functions
Add to your .envrc:
```bash
# Function to set up test database
setup_test_db() {
    createdb "${PROJECT_NAME}_test" 2>/dev/null || true
    export DATABASE_URL="postgresql://localhost/${PROJECT_NAME}_test"
}

# Call based on session
[[ "$SHPOOL_SESSION" == *-test ]] && setup_test_db
```

### Dynamic Configuration
```bash
# Load different configs based on git branch
if [[ -d .git ]]; then
    branch=$(git branch --show-current)
    case "$branch" in
        feature/*)
            export API_URL="http://localhost:3001"
            ;;
        main|master)
            export API_URL="https://api.production.com"
            ;;
    esac
fi
```

### CI/CD Integration
```bash
# Detect CI environment
if [[ "$CI" == "true" ]]; then
    export DATABASE_URL="postgresql://ci_user@localhost/test"
    export PARALLEL_WORKERS=4
fi
```

## 🔗 Combining with Other Features

### With Recording
```bash
# Auto-record when entering debug sessions
if [[ "$SHPOOL_SESSION" == *-debug ]]; then
    echo "🔴 Auto-recording debug session"
    spr auto "$SHPOOL_SESSION"
fi
```

### With Language Templates
```bash
# Enhance language templates with environment
lang python myapp  # Creates sessions
se setup python    # Adds environment management
```

## 📚 Resources

- **Quick Reference**: `~/.shpool-direnv-quickref.txt`
- **Templates**: `~/.shpool-direnv/templates/`
- **Demo**: Run `direnv-demo` anytime
- **direnv docs**: https://direnv.net

---

The direnv integration makes each shpool session smart about its purpose, automatically configuring the right environment for development, testing, or production work.
