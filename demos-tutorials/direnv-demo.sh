#!/bin/bash
# Practical direnv + shpool example project

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m'

PROJECT_NAME="weather-api"
PROJECT_DIR="/tmp/shpool-direnv-demo"

echo -e "${BLUE}=== direnv + shpool Integration Demo ===${NC}"
echo ""
echo "This demo will show you how direnv automatically manages"
echo "environment variables for different shpool sessions."
echo ""
read -p "Press enter to continue..."

# 1. Create demo project
echo -e "\n${YELLOW}Step 1: Creating demo Python project${NC}"
mkdir -p "$PROJECT_DIR/$PROJECT_NAME"
cd "$PROJECT_DIR/$PROJECT_NAME"

# Create project files
cat > requirements.txt << 'EOF'
flask==2.3.0
python-dotenv==1.0.0
requests==2.31.0
pytest==7.4.0
EOF

cat > app.py << 'EOF'
import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def hello():
    return jsonify({
        'message': 'Weather API',
        'environment': os.environ.get('FLASK_ENV', 'production'),
        'port': os.environ.get('PORT', '5000'),
        'session': os.environ.get('SHPOOL_SESSION', 'local'),
        'api_key_set': bool(os.environ.get('WEATHER_API_KEY'))
    })

@app.route('/config')
def config():
    # Show non-sensitive config
    return jsonify({
        'project': os.environ.get('PROJECT_NAME'),
        'session_type': os.environ.get('SESSION_TYPE'),
        'debug': os.environ.get('DEBUG', 'false'),
        'database': 'configured' if os.environ.get('DATABASE_URL') else 'not configured'
    })

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    debug = os.environ.get('DEBUG', 'false').lower() == 'true'
    app.run(host='0.0.0.0', port=port, debug=debug)
EOF

cat > test_app.py << 'EOF'
import os
import pytest
from app import app

def test_environment():
    """Test that test environment is properly set"""
    assert os.environ.get('TESTING') == '1'
    assert os.environ.get('DATABASE_URL') == 'sqlite:///:memory:'

def test_home_route():
    client = app.test_client()
    response = client.get('/')
    assert response.status_code == 200
    data = response.get_json()
    assert data['message'] == 'Weather API'
EOF

echo -e "${GREEN}✓ Project files created${NC}"

# 2. Create .envrc with session awareness
echo -e "\n${YELLOW}Step 2: Creating environment configuration${NC}"

cat > .envrc << 'ENVRC'
# Weather API environment configuration
# This file is automatically loaded by direnv

# Python environment
layout python3

# Base configuration
export PROJECT_NAME="weather-api"
export FLASK_APP="app.py"
export PYTHONPATH="$PWD:$PYTHONPATH"

# Default values (development)
export FLASK_ENV=${FLASK_ENV:-development}
export PORT=${PORT:-5000}
export LOG_LEVEL=${LOG_LEVEL:-info}

# Database (default to SQLite for dev)
export DATABASE_URL=${DATABASE_URL:-"sqlite:///dev.db"}

# === Session-specific configuration ===
# Different settings based on which shpool session we're in

if [[ -n "$SHPOOL_SESSION" ]]; then
    echo "🔧 Configuring for session: $SHPOOL_SESSION"
    
    case "$SHPOOL_SESSION" in
        *-main|*-dev)
            # Development session
            export SESSION_TYPE="development"
            export FLASK_ENV="development"
            export DEBUG=true
            export LOG_LEVEL="debug"
            echo "   → Development mode enabled"
            ;;
            
        *-server)
            # Server session
            export SESSION_TYPE="server"
            export PORT=8000
            export WORKERS=4
            export FLASK_ENV="development"
            export DEBUG=false
            echo "   → Server mode on port $PORT"
            ;;
            
        *-test)
            # Testing session
            export SESSION_TYPE="test"
            export TESTING=1
            export FLASK_ENV="testing"
            export DATABASE_URL="sqlite:///:memory:"
            export LOG_LEVEL="error"
            echo "   → Test mode with in-memory database"
            ;;
            
        *-production|*-prod)
            # Production-like session
            export SESSION_TYPE="production"
            export FLASK_ENV="production"
            export DEBUG=false
            export LOG_LEVEL="warning"
            export PORT=8080
            echo "   → Production mode (local simulation)"
            ;;
            
        *-debug)
            # Debug session
            export SESSION_TYPE="debug"
            export FLASK_ENV="development"
            export DEBUG=true
            export LOG_LEVEL="debug"
            export FLASK_DEBUG=1
            export PYTHONDEBUG=1
            echo "   → Debug mode with verbose logging"
            ;;
    esac
else
    echo "🔧 Local development environment (no shpool session)"
fi

# Load secrets from .envrc.local (not in version control)
if [ -f .envrc.local ]; then
    source .envrc.local
    echo "   → Loaded local secrets"
fi

# Show configuration summary
echo "📊 Environment ready:"
echo "   PROJECT_NAME: $PROJECT_NAME"
echo "   FLASK_ENV: $FLASK_ENV"
echo "   PORT: $PORT"
echo "   LOG_LEVEL: $LOG_LEVEL"
[[ -n "$VIRTUAL_ENV" ]] && echo "   VIRTUAL_ENV: $(basename $VIRTUAL_ENV)"
ENVRC

# Create .envrc.local for secrets
cat > .envrc.local << 'LOCAL'
# Local secrets (DO NOT COMMIT THIS FILE)
export WEATHER_API_KEY="your-secret-api-key-here"
export SECRET_KEY="your-flask-secret-key"
export SENTRY_DSN="https://your-sentry-dsn"
LOCAL

# Add to .gitignore
cat > .gitignore << 'GITIGNORE'
.envrc.local
__pycache__/
*.py[cod]
venv/
.venv/
*.db
.pytest_cache/
GITIGNORE

echo -e "${GREEN}✓ Environment configuration created${NC}"

# 3. Allow direnv
echo -e "\n${YELLOW}Step 3: Activating direnv${NC}"

if command -v direnv &>/dev/null; then
    direnv allow .
    echo -e "${GREEN}✓ direnv activated${NC}"
else
    echo -e "${YELLOW}⚠ direnv not installed - skipping activation${NC}"
fi

# 4. Show how different sessions get different environments
echo -e "\n${YELLOW}Step 4: Demonstrating session-specific environments${NC}"
echo ""
echo "Each shpool session automatically gets different settings:"
echo ""

echo -e "${BLUE}weather-api-main${NC} (Development):"
echo "  - DEBUG=true"
echo "  - FLASK_ENV=development"
echo "  - Full logging"
echo ""

echo -e "${BLUE}weather-api-server${NC} (Server):"
echo "  - PORT=8000"
echo "  - WORKERS=4"
echo "  - Optimized for serving"
echo ""

echo -e "${BLUE}weather-api-test${NC} (Testing):"
echo "  - TESTING=1"
echo "  - In-memory database"
echo "  - Minimal logging"
echo ""

echo -e "${BLUE}weather-api-debug${NC} (Debugging):"
echo "  - PYTHONDEBUG=1"
echo "  - Verbose logging"
echo "  - All debug flags enabled"
echo ""

# 5. Create helper scripts
echo -e "\n${YELLOW}Step 5: Creating helper scripts${NC}"

cat > run.sh << 'SCRIPT'
#!/bin/bash
# Run script that adapts to session type

case "$SESSION_TYPE" in
    server)
        echo "🚀 Starting production-like server..."
        gunicorn app:app --workers $WORKERS --bind 0.0.0.0:$PORT
        ;;
    test)
        echo "🧪 Running tests..."
        pytest -v
        ;;
    debug)
        echo "🐛 Starting debug server..."
        python -m pdb app.py
        ;;
    *)
        echo "💻 Starting development server..."
        flask run --host=0.0.0.0 --port=$PORT
        ;;
esac
SCRIPT
chmod +x run.sh

cat > show_env.py << 'SCRIPT'
#!/usr/bin/env python3
import os
import json

# Group environment variables
env_groups = {
    'Flask': ['FLASK_APP', 'FLASK_ENV', 'DEBUG'],
    'Session': ['SHPOOL_SESSION', 'SESSION_TYPE'],
    'Server': ['PORT', 'WORKERS', 'LOG_LEVEL'],
    'Database': ['DATABASE_URL'],
    'API Keys': ['WEATHER_API_KEY', 'SECRET_KEY'],
    'Python': ['VIRTUAL_ENV', 'PYTHONPATH', 'PYTHONDEBUG']
}

print("🔧 Current Environment Configuration")
print("=" * 40)

for group, vars in env_groups.items():
    print(f"\n{group}:")
    for var in vars:
        value = os.environ.get(var, '<not set>')
        # Mask sensitive values
        if var in ['WEATHER_API_KEY', 'SECRET_KEY', 'DATABASE_URL'] and value != '<not set>':
            if len(value) > 10:
                value = value[:4] + '***' + value[-4:]
            else:
                value = '***'
        print(f"  {var}: {value}")
SCRIPT
chmod +x show_env.py

echo -e "${GREEN}✓ Helper scripts created${NC}"

# 6. Show usage
echo -e "\n${PURPLE}=== How to Use ===${NC}"
echo ""
echo "1. Create shpool sessions:"
echo -e "   ${GREEN}lang python weather-api${NC}"
echo ""
echo "2. Connect to different sessions:"
echo -e "   ${GREEN}ssh dev.weather-api-main${NC}   # Development"
echo -e "   ${GREEN}ssh dev.weather-api-server${NC} # Server"
echo -e "   ${GREEN}ssh dev.weather-api-test${NC}   # Testing"
echo ""
echo "3. In each session, run:"
echo -e "   ${GREEN}./show_env.py${NC}  # See environment"
echo -e "   ${GREEN}./run.sh${NC}       # Run appropriate command"
echo ""
echo "4. Notice how each session has different settings!"
echo ""

# 7. Create comparison script
cat > compare_sessions.sh << 'COMPARE'
#!/bin/bash
# Compare environments across sessions

echo "🔍 Comparing environments across shpool sessions"
echo ""

sessions=("weather-api-main" "weather-api-server" "weather-api-test" "weather-api-debug")
vars=("FLASK_ENV" "PORT" "DEBUG" "DATABASE_URL" "LOG_LEVEL")

# Header
printf "%-20s" "Variable"
for session in "${sessions[@]}"; do
    printf "%-18s" "${session#weather-api-}"
done
echo ""
echo "$(printf '%.0s-' {1..90})"

# Compare each variable
for var in "${vars[@]}"; do
    printf "%-20s" "$var"
    for session in "${sessions[@]}"; do
        # Simulate what the value would be
        case "$session" in
            *-main)
                case "$var" in
                    FLASK_ENV) val="development";;
                    PORT) val="5000";;
                    DEBUG) val="true";;
                    DATABASE_URL) val="sqlite:///dev.db";;
                    LOG_LEVEL) val="debug";;
                esac
                ;;
            *-server)
                case "$var" in
                    FLASK_ENV) val="development";;
                    PORT) val="8000";;
                    DEBUG) val="false";;
                    DATABASE_URL) val="sqlite:///dev.db";;
                    LOG_LEVEL) val="info";;
                esac
                ;;
            *-test)
                case "$var" in
                    FLASK_ENV) val="testing";;
                    PORT) val="5000";;
                    DEBUG) val="false";;
                    DATABASE_URL) val="sqlite:///:memory:";;
                    LOG_LEVEL) val="error";;
                esac
                ;;
            *-debug)
                case "$var" in
                    FLASK_ENV) val="development";;
                    PORT) val="5000";;
                    DEBUG) val="true";;
                    DATABASE_URL) val="sqlite:///dev.db";;
                    LOG_LEVEL) val="debug";;
                esac
                ;;
        esac
        printf "%-18s" "$val"
    done
    echo ""
done

echo ""
echo "💡 Each session automatically gets appropriate settings!"
COMPARE
chmod +x compare_sessions.sh

# Final summary
echo -e "\n${GREEN}=== Demo Setup Complete! ===${NC}"
echo ""
echo "Project created at: $PROJECT_DIR/$PROJECT_NAME"
echo ""
echo "Try running:"
echo -e "  ${BLUE}cd $PROJECT_DIR/$PROJECT_NAME${NC}"
echo -e "  ${BLUE}./compare_sessions.sh${NC}"
echo ""
echo "Then create sessions and see the magic:"
echo -e "  ${BLUE}lang python weather-api${NC}"
echo -e "  ${BLUE}ssh dev.weather-api-server${NC}"
echo -e "  ${BLUE}./show_env.py${NC}"
echo ""
echo "📚 This demonstrates how direnv + shpool gives you:"
echo "  • Automatic environment switching"
echo "  • Session-specific configuration"
echo "  • Consistent development experience"
echo "  • Security through .envrc.local"
