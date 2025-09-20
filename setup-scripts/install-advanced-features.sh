#!/bin/bash
# Complete setup for session recording and language templates

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}Installing Advanced shpool Features${NC}"
echo "===================================="

# 1. Install recording functionality
echo -e "\n${YELLOW}1. Setting up session recording...${NC}"

# Add recording functions to shell config
cat >> ~/.bashrc << 'EOF'

# === Session Recording System ===
source ~/.shpool-recording.sh 2>/dev/null || echo "Recording not loaded"

# Quick recording alias
alias rec='spr record'
alias play='spr play'

# Auto-record important sessions
record_if_important() {
    local session=$1
    case $session in
        *debug*|*fix*|*hotfix*|*production*)
            echo "🔴 Auto-recording important session: $session"
            spr auto "$session"
            ;;
        *)
            ssh dev.$session
            ;;
    esac
}

# Override sp function to support auto-recording
sp_with_record() {
    local name=${1:-$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')}
    local record=${2:-""}
    
    if [ "$record" = "rec" ] || [ "$record" = "record" ]; then
        echo "📹 Recording session: $name"
        spr record "$name"
    else
        record_if_important "$name"
    fi
}
alias spr='sp_with_record'

EOF

# Copy recording script
cp ../advanced-features/shpool-recording.sh ~/.shpool-recording.sh
chmod +x ~/.shpool-recording.sh

# 2. Install language templates
echo -e "\n${YELLOW}2. Setting up language templates...${NC}"

# Add language functions to shell config
cat >> ~/.bashrc << 'EOF'

# === Language Templates System ===
source ~/.shpool-languages.sh 2>/dev/null || echo "Language templates not loaded"

# Smart project creation
new_project() {
    local lang=$1
    local name=$2
    
    if [ -z "$lang" ] || [ -z "$name" ]; then
        echo "Usage: new_project <language> <n>"
        echo "Example: new_project python my-api"
        return 1
    fi
    
    # Create and setup project
    mkdir -p "$HOME/projects/$name"
    cd "$HOME/projects/$name"
    
    # Initialize with language template
    lang $lang $name
    
    echo ""
    echo "Project created! Connect with:"
    echo "  ssh dev.$name-main"
}

# Quick project starter based on file detection
quick_start() {
    local detected=$(detect_language 2>/dev/null || echo "unknown")
    
    if [ "$detected" != "unknown" ]; then
        echo "🚀 Detected $detected project"
        lang $detected
    else
        echo "❓ Unknown project type"
        echo "Use: lang <language> to set up manually"
    fi
}

EOF

# Copy language templates script
cp ../advanced-features/shpool-languages.sh ~/.shpool-languages.sh
chmod +x ~/.shpool-languages.sh

# 3. Create combined helper script
cat > ~/.local/bin/shpool-dev << 'EOF'
#!/bin/bash
# Enhanced shpool development helper

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m'

show_menu() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║    🚀 shpool Development Suite     ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}Session Management:${NC}"
    echo "  1) List sessions          (spl)"
    echo "  2) Interactive picker     (sps)"
    echo "  3) Create new session     (sp)"
    echo "  4) Kill session          (spk)"
    echo ""
    echo -e "${PURPLE}Language Environments:${NC}"
    echo "  5) Python environment    (lang python)"
    echo "  6) Node.js environment   (lang node)"
    echo "  7) Ruby environment      (lang ruby)"
    echo "  8) Go environment        (lang go)"
    echo "  9) Rust environment      (lang rust)"
    echo "  0) Auto-detect language  (lang auto)"
    echo ""
    echo -e "${YELLOW}Recording & Playback:${NC}"
    echo "  r) Record session        (spr record)"
    echo "  p) Play recording        (spr browse)"
    echo "  l) List recordings       (spr list)"
    echo ""
    echo -e "${BLUE}Utilities:${NC}"
    echo "  h) Health check          (health)"
    echo "  d) Dashboard             (dash)"
    echo "  n) New project wizard"
    echo "  q) Quit"
    echo ""
    echo -n "Select option: "
}

# Main menu loop
while true; do
    show_menu
    read -n 1 option
    echo ""
    
    case $option in
        1) spl; read -p "Press enter to continue...";;
        2) sps;;
        3) 
            read -p "Session name: " name
            sp $name
            ;;
        4)
            read -p "Session to kill: " name
            spk $name
            read -p "Press enter to continue..."
            ;;
        5) lang python; break;;
        6) lang node; break;;
        7) lang ruby; break;;
        8) lang go; break;;
        9) lang rust; break;;
        0) lang auto; break;;
        r)
            read -p "Recording name: " name
            spr record $name
            ;;
        p) spr browse;;
        l) spr list; read -p "Press enter to continue...";;
        h) health; read -p "Press enter to continue...";;
        d) dash;;
        n)
            echo ""
            read -p "Language: " lang
            read -p "Project name: " name
            new_project $lang $name
            break
            ;;
        q) break;;
        *) echo "Invalid option";;
    esac
done
EOF

chmod +x ~/.local/bin/shpool-dev

# 4. Create demo recording
echo -e "\n${YELLOW}3. Creating demo recording...${NC}"

cat > ~/.local/bin/demo-recording << 'DEMO'
#!/bin/bash
# Demo recording script

echo "🎬 Recording shpool demo..."
echo ""
echo "This will demonstrate:"
echo "1. Creating a Python project"
echo "2. Setting up sessions"
echo "3. Basic workflow"
echo ""
read -p "Press enter to start..."

# Start recording
asciinema rec ~/.shpool-recordings/demo.cast --overwrite << 'SCRIPT'
# Show available sessions
echo "$ spl"
spl

# Create a new Python project
echo ""
echo "$ lang python demo-api"
cd /tmp
mkdir -p demo-api && cd demo-api
touch requirements.txt
echo "flask" > requirements.txt

# Simulate language detection
echo ""
echo "🔍 Detected language: python"
echo "🚀 Creating python development environment"
echo "   Project: demo-api"
echo ""
echo "🐍 Python Environment"
echo "✅ Development environment ready!"
echo "   Connect with: ssh dev.demo-api-main"

# Show the recording system
echo ""
echo "$ spr list"
echo "📼 Available recordings:"
echo "  • demo-2024-01-15"
echo "  • debug-session-2024-01-14"

echo ""
echo "Demo complete! 🎉"
SCRIPT

echo "✅ Demo recording created!"
echo "   Play with: spr play demo"
DEMO

chmod +x ~/.local/bin/demo-recording

# 5. Install optional dependencies
echo -e "\n${YELLOW}4. Checking optional dependencies...${NC}"

install_optional() {
    local tool=$1
    local brew_pkg=$2
    local purpose=$3
    
    if ! command -v $tool &>/dev/null; then
        echo -e "  ${YELLOW}$tool${NC} - $purpose"
        echo -e "    Install with: ${BLUE}brew install $brew_pkg${NC}"
    else
        echo -e "  ${GREEN}✓ $tool${NC} - $purpose"
    fi
}

echo -e "\n${BLUE}Recording tools:${NC}"
install_optional "asciinema" "asciinema" "Better terminal recording"
install_optional "agg" "agg" "Convert recordings to GIF"
install_optional "svg-term" "svg-term-cli" "Convert to SVG (npm -g)"

echo -e "\n${BLUE}Development tools:${NC}"
install_optional "fzf" "fzf" "Interactive selection"
install_optional "jq" "jq" "JSON processing"
install_optional "watch" "watch" "Live monitoring"

# 6. Create quick reference
cat > ~/.shpool-quickref.txt << 'QUICKREF'
SHPOOL QUICK REFERENCE
====================

## Session Commands
sp [name]          Create/attach session (current dir if no name)
sps                Interactive session picker
spl                List all sessions  
spk <n>         Kill session
health             Check connection status
dash               Live dashboard

## Language Setup
lang python        Python environment (main, repl, server)
lang node          Node.js environment  
lang ruby          Ruby/Rails environment
lang go            Go environment
lang rust          Rust/Cargo environment
lang auto          Auto-detect language

## Recording
spr record [name]  Start recording
spr play <n>    Replay session
spr browse         Interactive browser
spr export <n>  Export to GIF
spr list           List recordings

## Project Creation
new_project <lang> <n>   Full project setup
quick_start                    Auto-detect and setup

## Advanced
sp <n> rec      Record while creating session
broadcast <cmd>        Run command in all sessions
gits                   Git branch session

## Keybindings (in Neovim)
Ctrl+Space Ctrl+D      Detach from session
<leader>l              Fix terminal resize

QUICKREF

echo -e "\n${GREEN}✅ Installation complete!${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. Source your shell: ${YELLOW}source ~/.bashrc${NC}"
echo "2. Try the menu: ${YELLOW}shpool-dev${NC}"
echo "3. Quick reference: ${YELLOW}cat ~/.shpool-quickref.txt${NC}"
echo ""
echo -e "${GREEN}New commands available:${NC}"
echo "  • ${BLUE}lang <language>${NC} - Set up language environment"
echo "  • ${BLUE}spr record${NC} - Record terminal session"
echo "  • ${BLUE}new_project${NC} - Create new project with template"
echo "  • ${BLUE}shpool-dev${NC} - Interactive menu"

# Create activation marker
touch ~/.shpool-advanced-installed
