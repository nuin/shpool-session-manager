#!/bin/bash
# Interactive tutorial for session recording and language templates

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
RED='\033[0;31m'
NC='\033[0m'

# Tutorial state
TUTORIAL_DIR="/tmp/shpool-tutorial"
mkdir -p "$TUTORIAL_DIR"

# Helper functions
pause() {
    echo ""
    echo -e "${YELLOW}Press enter to continue...${NC}"
    read
}

clear_screen() {
    clear
    echo -e "${BLUE}=== shpool Advanced Features Tutorial ===${NC}"
    echo ""
}

simulate_typing() {
    local text=$1
    echo -n -e "${GREEN}$ ${NC}"
    for (( i=0; i<${#text}; i++ )); do
        echo -n "${text:$i:1}"
        sleep 0.05
    done
    echo ""
    sleep 0.5
}

# Tutorial sections
intro() {
    clear_screen
    echo -e "${PURPLE}Welcome to the shpool Advanced Features Tutorial!${NC}"
    echo ""
    echo "This interactive tutorial will show you:"
    echo "  • 📹 Session recording and playback"
    echo "  • 🚀 Language-specific development environments"
    echo "  • 💡 Best practices and workflows"
    echo ""
    echo "The tutorial takes about 5-10 minutes."
    pause
}

recording_basics() {
    clear_screen
    echo -e "${PURPLE}📹 Section 1: Session Recording Basics${NC}"
    echo ""
    echo "Session recording lets you capture terminal sessions for:"
    echo "  • Debugging and troubleshooting"
    echo "  • Creating documentation"
    echo "  • Sharing knowledge with team members"
    echo "  • Reviewing your own work"
    pause
    
    echo ""
    echo "Let's record a simple session:"
    echo ""
    simulate_typing "spr record tutorial-demo"
    echo -e "${YELLOW}🔴 Starting recording: tutorial-demo${NC}"
    echo "   Output: ~/.shpool-recordings/tutorial-demo.typescript"
    echo "   Press Ctrl+D or type 'exit' to stop recording"
    echo ""
    sleep 2
    
    echo -e "${GREEN}$ ${NC}echo 'Hello from the recording!'"
    echo "Hello from the recording!"
    sleep 1
    
    echo -e "${GREEN}$ ${NC}date"
    date
    sleep 1
    
    echo -e "${GREEN}$ ${NC}exit"
    echo ""
    echo -e "${GREEN}✅ Recording saved${NC}"
    
    pause
    
    echo ""
    echo "Now let's list our recordings:"
    echo ""
    simulate_typing "spr list"
    echo "📼 Available recordings:"
    echo "  • tutorial-demo"
    echo "  • debug-session-2024-01-14"
    echo "  • production-fix-2024-01-13"
    
    pause
}

recording_playback() {
    clear_screen
    echo -e "${PURPLE}📹 Section 2: Playing Back Recordings${NC}"
    echo ""
    echo "You can replay any recording:"
    echo ""
    simulate_typing "spr play tutorial-demo"
    echo -e "${YELLOW}🎬 Replaying session: tutorial-demo${NC}"
    echo "   Controls: Space=pause, Ctrl+C=stop"
    echo ""
    sleep 1
    
    # Simulate playback
    echo -e "${GREEN}$ ${NC}echo 'Hello from the recording!'"
    sleep 0.5
    echo "Hello from the recording!"
    sleep 0.5
    echo -e "${GREEN}$ ${NC}date"
    sleep 0.5
    date
    sleep 0.5
    echo -e "${GREEN}$ ${NC}exit"
    
    pause
    
    echo ""
    echo "You can also browse recordings interactively:"
    echo ""
    simulate_typing "spr browse"
    echo -e "${YELLOW}(This would open an interactive browser with fzf)${NC}"
    
    pause
}

recording_export() {
    clear_screen
    echo -e "${PURPLE}📹 Section 3: Exporting Recordings${NC}"
    echo ""
    echo "Convert recordings to shareable formats:"
    echo ""
    simulate_typing "spr export tutorial-demo gif"
    echo "🎥 Exporting to gif..."
    echo -e "${GREEN}✅ Exported to: ~/.shpool-recordings/tutorial-demo.gif${NC}"
    echo ""
    echo "Supported formats:"
    echo "  • GIF - Animated images for documentation"
    echo "  • SVG - Scalable graphics for web"
    echo "  • MP4 - Video files for presentations"
    
    pause
}

language_templates_intro() {
    clear_screen
    echo -e "${PURPLE}🚀 Section 4: Language-Specific Environments${NC}"
    echo ""
    echo "shpool can create optimized development environments for:"
    echo "  • Python (with venv, IPython, server sessions)"
    echo "  • Node.js (with npm/yarn, dev server, REPL)"
    echo "  • Ruby (with rbenv/rvm, Rails console)"
    echo "  • Go (with module support, build/run sessions)"
    echo "  • Rust (with cargo, watch mode)"
    echo ""
    echo "Each language gets multiple purpose-built sessions!"
    
    pause
}

python_environment() {
    clear_screen
    echo -e "${PURPLE}🐍 Python Development Environment${NC}"
    echo ""
    echo "Let's create a Python project:"
    echo ""
    
    cd "$TUTORIAL_DIR"
    mkdir -p flask-api
    cd flask-api
    
    simulate_typing "lang python flask-api"
    echo ""
    echo -e "${BLUE}🚀 Creating python development environment${NC}"
    echo "   Project: flask-api"
    echo ""
    echo -e "${PURPLE}🐍 Python Environment${NC}"
    echo ""
    echo "Creating sessions:"
    echo "  ✓ flask-api-main   (Editor + Git)"
    echo "  ✓ flask-api-repl   (IPython REPL)"
    echo "  ✓ flask-api-server (Dev server)"
    echo ""
    echo -e "${GREEN}✅ Development environment ready!${NC}"
    echo "   Connect with: ssh dev.flask-api-main"
    
    pause
    
    echo ""
    echo "What you get:"
    echo ""
    echo -e "${BLUE}Main session:${NC}"
    echo "  • Virtual environment activated"
    echo "  • Git status shown"
    echo "  • Editor ready (nvim/vim)"
    echo ""
    echo -e "${BLUE}REPL session:${NC}"
    echo "  • IPython with common imports"
    echo "  • Project environment loaded"
    echo "  • Interactive testing"
    echo ""
    echo -e "${BLUE}Server session:${NC}"
    echo "  • Ready for Flask/Django/FastAPI"
    echo "  • Hot reload configured"
    echo "  • Logs and debugging"
    
    pause
}

node_environment() {
    clear_screen
    echo -e "${PURPLE}📦 Node.js Development Environment${NC}"
    echo ""
    
    cd "$TUTORIAL_DIR"
    mkdir -p react-app
    cd react-app
    echo '{"name": "react-app", "dependencies": {"react": "^18.0.0"}}' > package.json
    
    simulate_typing "lang node react-app"
    echo ""
    echo -e "${BLUE}🚀 Creating node development environment${NC}"
    echo "   Project: react-app"
    echo ""
    echo -e "${PURPLE}📦 Node.js Environment${NC}"
    echo ""
    echo "npm project detected"
    echo "React detected"
    echo ""
    echo "Creating sessions:"
    echo "  ✓ react-app-main   (Editor + Git)"
    echo "  ✓ react-app-server (Dev server)"
    echo "  ✓ react-app-test   (Testing + REPL)"
    echo ""
    echo -e "${GREEN}✅ Development environment ready!${NC}"
    
    pause
}

auto_detection() {
    clear_screen
    echo -e "${PURPLE}🔍 Section 5: Auto-Detection${NC}"
    echo ""
    echo "shpool can detect your project type automatically:"
    echo ""
    
    cd "$TUTORIAL_DIR/flask-api"
    echo "flask==2.0.0" > requirements.txt
    
    simulate_typing "lang auto"
    echo ""
    echo -e "${GREEN}🔍 Detected language: python${NC}"
    echo -e "${BLUE}🚀 Creating python development environment${NC}"
    echo "   (Creates appropriate sessions automatically)"
    
    pause
    
    echo ""
    echo "Detection works by checking for:"
    echo "  • Python: requirements.txt, setup.py, pyproject.toml"
    echo "  • Node: package.json"
    echo "  • Ruby: Gemfile, Rakefile"
    echo "  • Go: go.mod, go.sum"
    echo "  • Rust: Cargo.toml"
    echo "  • And more..."
    
    pause
}

workflow_example() {
    clear_screen
    echo -e "${PURPLE}💡 Section 6: Complete Workflow Example${NC}"
    echo ""
    echo "Let's see a real development workflow:"
    echo ""
    
    echo "1. Create a new project:"
    simulate_typing "new_project python weather-api"
    echo "   → Creates directory structure"
    echo "   → Applies Python template"
    echo "   → Initializes git"
    echo "   → Sets up sessions"
    echo ""
    sleep 1
    
    echo "2. Start recording important work:"
    simulate_typing "sp weather-api-main rec"
    echo "   → Starts session WITH recording"
    echo ""
    sleep 1
    
    echo "3. Work across multiple sessions:"
    echo "   Terminal 1: ssh dev.weather-api-main  (coding)"
    echo "   Terminal 2: ssh dev.weather-api-repl  (testing)"
    echo "   Terminal 3: ssh dev.weather-api-server (running)"
    echo ""
    sleep 1
    
    echo "4. Share knowledge:"
    simulate_typing "spr export weather-api-debug gif"
    echo "   → Creates shareable GIF of your debugging session"
    
    pause
}

best_practices() {
    clear_screen
    echo -e "${PURPLE}📚 Section 7: Best Practices${NC}"
    echo ""
    echo -e "${BLUE}Recording Tips:${NC}"
    echo "  • Auto-record debugging sessions: *debug*, *fix*, *hotfix*"
    echo "  • Use meaningful names: feature-x-implementation"
    echo "  • Clean old recordings: spr clean 30"
    echo "  • Export important sessions for documentation"
    echo ""
    echo -e "${BLUE}Language Environment Tips:${NC}"
    echo "  • Use 'lang auto' in existing projects"
    echo "  • Customize templates in ~/.shpool-templates/"
    echo "  • Create .session files for project defaults"
    echo "  • Combine with your IDE for best experience"
    echo ""
    echo -e "${BLUE}General Workflow:${NC}"
    echo "  • One session per concern (edit, run, test, logs)"
    echo "  • Use project-based naming: project-purpose"
    echo "  • Leverage shell functions: sp, sps, spl"
    echo "  • Keep sessions clean: spk to remove unused"
    
    pause
}

quick_reference() {
    clear_screen
    echo -e "${PURPLE}📋 Quick Reference${NC}"
    echo ""
    echo -e "${BLUE}Most Used Commands:${NC}"
    echo ""
    echo "  ${GREEN}lang python${NC}        → Python environment"
    echo "  ${GREEN}lang auto${NC}          → Auto-detect and setup"
    echo "  ${GREEN}spr record${NC}         → Start recording"
    echo "  ${GREEN}spr browse${NC}         → Browse recordings"
    echo "  ${GREEN}new_project <l> <n>${NC} → Complete project setup"
    echo ""
    echo -e "${BLUE}Handy Aliases:${NC}"
    echo ""
    echo "  ${GREEN}rec${NC}     → spr record"
    echo "  ${GREEN}play${NC}    → spr play"
    echo "  ${GREEN}pydev${NC}   → lang python"
    echo "  ${GREEN}nodedev${NC} → lang node"
    echo ""
    echo -e "${BLUE}Pro Tips:${NC}"
    echo "  • Check ~/.shpool-quickref.txt for more"
    echo "  • Run 'shpool-dev' for interactive menu"
    echo "  • Customize ~/.shpool-templates/ for your needs"
    
    pause
}

conclusion() {
    clear_screen
    echo -e "${GREEN}🎉 Congratulations!${NC}"
    echo ""
    echo "You've learned about:"
    echo "  ✅ Recording and replaying sessions"
    echo "  ✅ Creating language-specific environments"
    echo "  ✅ Auto-detection and templates"
    echo "  ✅ Best practices and workflows"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo "1. Try recording your next debugging session"
    echo "2. Set up your current project with 'lang auto'"
    echo "3. Explore the interactive menu: 'shpool-dev'"
    echo "4. Customize templates for your workflow"
    echo ""
    echo -e "${YELLOW}Happy coding with shpool! 🚀${NC}"
    echo ""
    
    # Cleanup
    rm -rf "$TUTORIAL_DIR"
}

# Main tutorial flow
main() {
    intro
    recording_basics
    recording_playback
    recording_export
    language_templates_intro
    python_environment
    node_environment
    auto_detection
    workflow_example
    best_practices
    quick_reference
    conclusion
}

# Run tutorial
main
