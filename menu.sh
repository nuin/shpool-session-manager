#!/bin/bash
# Interactive menu system for shpool session manager

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly PURPLE='\033[0;35m'
readonly CYAN='\033[0;36m'
readonly RED='\033[0;31m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Configuration
readonly VERSION="2.0.0"
readonly SHPOOL_DIR="$HOME/.shpool"
readonly CONFIG_DIR="$HOME/.config/shpool"

# Clear screen and show header
show_header() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                                                              ║${NC}"
    echo -e "${CYAN}║${BOLD}         SHPOOL SESSION MANAGER - Main Menu v${VERSION}         ${NC}${CYAN}║${NC}"
    echo -e "${CYAN}║                                                              ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
}

# Show session status
show_status() {
    echo -e "${YELLOW}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${YELLOW}│ Current Sessions:                                          │${NC}"
    echo -e "${YELLOW}├─────────────────────────────────────────────────────────────┤${NC}"
    
    if command -v shpool &>/dev/null && shpool list &>/dev/null 2>&1; then
        local count=$(shpool list 2>/dev/null | tail -n +2 | wc -l)
        if [[ $count -gt 0 ]]; then
            shpool list 2>/dev/null | tail -n +2 | head -5 | while read -r line; do
                printf "${YELLOW}│${NC} %-59s ${YELLOW}│${NC}\n" "$line"
            done
            if [[ $count -gt 5 ]]; then
                printf "${YELLOW}│${NC} %-59s ${YELLOW}│${NC}\n" "... and $((count - 5)) more"
            fi
        else
            printf "${YELLOW}│${NC} %-59s ${YELLOW}│${NC}\n" "No active sessions"
        fi
    else
        printf "${YELLOW}│${NC} ${RED}%-59s${NC} ${YELLOW}│${NC}\n" "Shpool not installed or not working"
    fi
    
    echo -e "${YELLOW}└─────────────────────────────────────────────────────────────┘${NC}"
    echo
}

# Main menu
show_main_menu() {
    echo -e "${BLUE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${BLUE}│                      MAIN MENU                             │${NC}"
    echo -e "${BLUE}├─────────────────────────────────────────────────────────────┤${NC}"
    echo -e "${BLUE}│                                                             │${NC}"
    echo -e "${BLUE}│  ${BOLD}Session Management${NC}${BLUE}                                        │${NC}"
    echo -e "${BLUE}│    ${GREEN}1${NC}) Create/Attach Session                                │${NC}"
    echo -e "${BLUE}│    ${GREEN}2${NC}) List All Sessions                                    │${NC}"
    echo -e "${BLUE}│    ${GREEN}3${NC}) Interactive Session Picker                          │${NC}"
    echo -e "${BLUE}│    ${GREEN}4${NC}) Kill Session                                        │${NC}"
    echo -e "${BLUE}│    ${GREEN}5${NC}) Session Status Dashboard                            │${NC}"
    echo -e "${BLUE}│                                                             │${NC}"
    echo -e "${BLUE}│  ${BOLD}Workspaces${NC}${BLUE}                                                │${NC}"
    echo -e "${BLUE}│    ${GREEN}6${NC}) Create Project Workspace                            │${NC}"
    echo -e "${BLUE}│    ${GREEN}7${NC}) Language-Specific Workspace                         │${NC}"
    echo -e "${BLUE}│    ${GREEN}8${NC}) Development Presets                                 │${NC}"
    echo -e "${BLUE}│                                                             │${NC}"
    echo -e "${BLUE}│  ${BOLD}Advanced Features${NC}${BLUE}                                         │${NC}"
    echo -e "${BLUE}│    ${GREEN}9${NC}) Session Recording                                   │${NC}"
    echo -e "${BLUE}│    ${GREEN}10${NC}) Configuration & Settings                           │${NC}"
    echo -e "${BLUE}│    ${GREEN}11${NC}) Installation & Setup                              │${NC}"
    echo -e "${BLUE}│                                                             │${NC}"
    echo -e "${BLUE}│  ${BOLD}Help & Info${NC}${BLUE}                                              │${NC}"
    echo -e "${BLUE}│    ${GREEN}12${NC}) Quick Help & Commands                              │${NC}"
    echo -e "${BLUE}│    ${GREEN}13${NC}) System Diagnostics                                 │${NC}"
    echo -e "${BLUE}│    ${GREEN}14${NC}) Documentation                                      │${NC}"
    echo -e "${BLUE}│                                                             │${NC}"
    echo -e "${BLUE}│    ${RED}Q${NC}) Quit                                                │${NC}"
    echo -e "${BLUE}│                                                             │${NC}"
    echo -e "${BLUE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo
}

# Session management submenu
session_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║              SESSION MANAGEMENT                              ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    case "${1:-}" in
        create)
            read -p "Session name (leave empty for directory name): " name
            if [[ -z "$name" ]]; then
                name=$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
            fi
            echo -e "\n${GREEN}Creating session: $name${NC}"
            shpool attach "$name" --create-if-not-exists
            ;;
        list)
            echo -e "${BOLD}Active Sessions:${NC}\n"
            if command -v shpool &>/dev/null; then
                shpool list
            else
                echo -e "${RED}Shpool not installed${NC}"
            fi
            ;;
        picker)
            if command -v fzf &>/dev/null; then
                local session
                session=$(shpool list | tail -n +2 | awk '{print $1}' | \
                    fzf --prompt="Select session: " --height=15 --layout=reverse --border)
                if [[ -n "$session" ]]; then
                    shpool attach "$session"
                fi
            else
                echo -e "${RED}fzf not installed. Install with: brew install fzf${NC}"
            fi
            ;;
        kill)
            shpool list | tail -n +2 | awk '{print $1}' | nl
            read -p "Enter number of session to kill: " num
            if [[ -n "$num" ]]; then
                local session=$(shpool list | tail -n +2 | awk '{print $1}' | sed -n "${num}p")
                if [[ -n "$session" ]]; then
                    read -p "Kill session '$session'? [y/N] " confirm
                    if [[ "$confirm" =~ ^[Yy]$ ]]; then
                        shpool kill "$session"
                        echo -e "${GREEN}Session killed: $session${NC}"
                    fi
                fi
            fi
            ;;
        status)
            watch -n 2 -c "
                echo -e '${CYAN}=== SHPOOL SESSION STATUS ===${NC}'
                shpool list
                echo ''
                echo -e '${YELLOW}System Load:${NC}' \$(uptime | awk -F'load average:' '{print \$2}')
                echo -e '${YELLOW}Memory:${NC}' \$(free -h 2>/dev/null | grep Mem | awk '{print \$3\"/\"\$2}' || echo 'N/A')
            "
            ;;
    esac
    
    [[ -z "${1:-}" ]] || { echo; read -p "Press Enter to continue..."; }
}

# Workspace submenu
workspace_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                    WORKSPACE MANAGEMENT                      ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${BOLD}Select Workspace Type:${NC}\n"
    echo "  1) Generic Project Workspace"
    echo "  2) Auto-detect Language"
    echo "  3) Python Workspace"
    echo "  4) JavaScript/Node Workspace"
    echo "  5) Go Workspace"
    echo "  6) Rust Workspace"
    echo "  7) Ruby Workspace"
    echo "  8) Back to Main Menu"
    echo
    
    read -p "Choice [1-8]: " choice
    
    case $choice in
        1)
            read -p "Project name: " project
            project="${project:-$(basename "$PWD")}"
            echo -e "\n${GREEN}Creating workspace: $project${NC}"
            for session in main test logs server; do
                shpool attach "${project}-${session}" --create-if-not-exists --detach
                echo "  ✓ ${project}-${session}"
            done
            echo -e "\n${GREEN}Workspace ready!${NC}"
            read -p "Attach to main session? [Y/n] " attach
            [[ "$attach" =~ ^[Nn]$ ]] || shpool attach "${project}-main"
            ;;
        2)
            if [[ -f "$HOME/.local/bin/sp-lang" ]]; then
                "$HOME/.local/bin/sp-lang" auto
            else
                echo -e "${RED}Language detection not installed${NC}"
            fi
            ;;
        3|4|5|6|7)
            local langs=("" "" "python" "javascript" "go" "rust" "ruby")
            local lang="${langs[$choice]}"
            read -p "Project name: " project
            project="${project:-$(basename "$PWD")}"
            
            if [[ -f "$HOME/.local/bin/sp-lang" ]]; then
                "$HOME/.local/bin/sp-lang" "$lang" "$project"
            else
                echo -e "${RED}Language workspaces not installed${NC}"
            fi
            ;;
        8)
            return
            ;;
    esac
    
    echo
    read -p "Press Enter to continue..."
}

# Recording submenu
recording_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                   SESSION RECORDING                          ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${BOLD}Recording Options:${NC}\n"
    echo "  1) Start Recording"
    echo "  2) List Recordings"
    echo "  3) Play Recording"
    echo "  4) Clean Old Recordings"
    echo "  5) Back to Main Menu"
    echo
    
    read -p "Choice [1-5]: " choice
    
    case $choice in
        1)
            read -p "Recording name (leave empty for timestamp): " name
            if command -v script &>/dev/null; then
                local record_dir="$HOME/.shpool-recordings"
                mkdir -p "$record_dir"
                name="${name:-$(date +%Y%m%d-%H%M%S)}"
                echo -e "\n${GREEN}Starting recording: $name${NC}"
                echo "Press Ctrl+D to stop recording"
                script "$record_dir/${name}.typescript"
            else
                echo -e "${RED}script command not found${NC}"
            fi
            ;;
        2)
            local record_dir="$HOME/.shpool-recordings"
            if [[ -d "$record_dir" ]]; then
                echo -e "${BOLD}Available recordings:${NC}\n"
                ls -1 "$record_dir"/*.typescript 2>/dev/null | while read -r file; do
                    [[ -f "$file" ]] && echo "  • $(basename "$file" .typescript)"
                done || echo "  No recordings found"
            else
                echo "No recordings directory"
            fi
            ;;
        3)
            local record_dir="$HOME/.shpool-recordings"
            ls -1 "$record_dir"/*.typescript 2>/dev/null | while read -r file; do
                [[ -f "$file" ]] && echo "  • $(basename "$file" .typescript)"
            done
            read -p "Enter recording name: " name
            if [[ -f "$record_dir/${name}.typescript" ]]; then
                cat "$record_dir/${name}.typescript" | less
            else
                echo -e "${RED}Recording not found${NC}"
            fi
            ;;
        4)
            read -p "Delete recordings older than how many days? [7]: " days
            days="${days:-7}"
            find "$HOME/.shpool-recordings" -name "*.typescript" -mtime +$days -delete
            echo -e "${GREEN}Cleaned old recordings${NC}"
            ;;
        5)
            return
            ;;
    esac
    
    [[ $choice == 5 ]] || { echo; read -p "Press Enter to continue..."; }
}

# Configuration menu
config_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                 CONFIGURATION & SETTINGS                     ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${BOLD}Configuration Options:${NC}\n"
    echo "  1) View Current Config"
    echo "  2) Edit Config File"
    echo "  3) Reset to Defaults"
    echo "  4) Shell Integration Status"
    echo "  5) Back to Main Menu"
    echo
    
    read -p "Choice [1-5]: " choice
    
    case $choice in
        1)
            local config_file="$CONFIG_DIR/config.toml"
            if [[ -f "$config_file" ]]; then
                echo -e "\n${BOLD}Current Configuration:${NC}\n"
                cat "$config_file"
            else
                echo -e "\n${YELLOW}No config file found${NC}"
            fi
            ;;
        2)
            local config_file="$CONFIG_DIR/config.toml"
            mkdir -p "$CONFIG_DIR"
            ${EDITOR:-nano} "$config_file"
            ;;
        3)
            mkdir -p "$CONFIG_DIR"
            cat > "$CONFIG_DIR/config.toml" << 'EOF'
[sessions]
default_shell = "bash"
cleanup_on_exit = true

[keybindings]
detach = "Ctrl+b d"

[appearance]
status_format = "session: %s"
EOF
            echo -e "${GREEN}Config reset to defaults${NC}"
            ;;
        4)
            echo -e "\n${BOLD}Shell Integration Status:${NC}\n"
            
            for rc in ~/.bashrc ~/.zshrc ~/.config/fish/config.fish; do
                if [[ -f "$rc" ]]; then
                    if grep -q "Shpool Session Manager" "$rc" 2>/dev/null; then
                        echo -e "  ${GREEN}✓${NC} $(basename "$rc")"
                    else
                        echo -e "  ${RED}✗${NC} $(basename "$rc")"
                    fi
                fi
            done
            ;;
        5)
            return
            ;;
    esac
    
    [[ $choice == 5 ]] || { echo; read -p "Press Enter to continue..."; }
}

# Help menu
help_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                      QUICK HELP                              ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${BOLD}Essential Commands:${NC}\n"
    echo -e "  ${GREEN}sp [name]${NC}     - Create/attach to session"
    echo -e "  ${GREEN}spl${NC}           - List all sessions"
    echo -e "  ${GREEN}spk <name>${NC}    - Kill a session"
    echo -e "  ${GREEN}sps${NC}           - Interactive session picker"
    echo -e "  ${GREEN}spst${NC}          - Enhanced status display"
    echo -e "  ${GREEN}workspace${NC}     - Create project workspace"
    echo
    
    echo -e "${BOLD}Advanced Commands:${NC}\n"
    echo -e "  ${GREEN}spgit${NC}         - Git branch-aware sessions"
    echo -e "  ${GREEN}spdev${NC}         - Development presets"
    echo -e "  ${GREEN}lang auto${NC}     - Auto-detect language workspace"
    echo -e "  ${GREEN}spr record${NC}    - Record terminal session"
    echo -e "  ${GREEN}sp-tui${NC}        - Text UI for session management"
    echo
    
    echo -e "${BOLD}Keyboard Shortcuts:${NC}\n"
    echo -e "  ${GREEN}Ctrl+b d${NC}      - Detach from session (default)"
    echo -e "  ${GREEN}Ctrl+d${NC}        - Exit/close session"
    echo
    
    read -p "Press Enter to continue..."
}

# System diagnostics
diagnostics_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                   SYSTEM DIAGNOSTICS                         ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${BOLD}System Check:${NC}\n"
    
    # Check shpool
    if command -v shpool &>/dev/null; then
        echo -e "  ${GREEN}✓${NC} shpool installed: $(shpool --version 2>/dev/null || echo 'version unknown')"
    else
        echo -e "  ${RED}✗${NC} shpool not found"
    fi
    
    # Check optional tools
    for tool in fzf tmux git htop; do
        if command -v $tool &>/dev/null; then
            echo -e "  ${GREEN}✓${NC} $tool installed"
        else
            echo -e "  ${YELLOW}○${NC} $tool not installed (optional)"
        fi
    done
    
    # Check directories
    echo -e "\n${BOLD}Directories:${NC}\n"
    for dir in "$HOME/.local/bin" "$CONFIG_DIR" "$HOME/.shpool-recordings"; do
        if [[ -d "$dir" ]]; then
            echo -e "  ${GREEN}✓${NC} $dir exists"
        else
            echo -e "  ${YELLOW}○${NC} $dir not found"
        fi
    done
    
    # Check PATH
    echo -e "\n${BOLD}PATH Check:${NC}\n"
    if echo "$PATH" | grep -q "$HOME/.local/bin"; then
        echo -e "  ${GREEN}✓${NC} ~/.local/bin in PATH"
    else
        echo -e "  ${RED}✗${NC} ~/.local/bin not in PATH"
    fi
    
    # Session count
    echo -e "\n${BOLD}Session Status:${NC}\n"
    if command -v shpool &>/dev/null; then
        local count=$(shpool list 2>/dev/null | tail -n +2 | wc -l)
        echo -e "  Active sessions: ${GREEN}$count${NC}"
    fi
    
    read -p "Press Enter to continue..."
}

# Installation menu
install_menu() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                  INSTALLATION & SETUP                        ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    
    echo -e "${BOLD}Installation Options:${NC}\n"
    echo "  1) Run Full Installation"
    echo "  2) Install Shpool Only"
    echo "  3) Add Shell Integration"
    echo "  4) Install Optional Tools"
    echo "  5) Back to Main Menu"
    echo
    
    read -p "Choice [1-5]: " choice
    
    case $choice in
        1)
            if [[ -f "./install.sh" ]]; then
                echo -e "\n${GREEN}Running full installation...${NC}\n"
                bash ./install.sh --full
            else
                echo -e "${RED}install.sh not found${NC}"
            fi
            ;;
        2)
            if [[ -f "./install.sh" ]]; then
                echo -e "\n${GREEN}Installing shpool...${NC}\n"
                bash ./install.sh --minimal
            else
                echo -e "${RED}install.sh not found${NC}"
            fi
            ;;
        3)
            if [[ -f "./setup-scripts/tmux-replacement-setup.sh" ]]; then
                bash ./setup-scripts/tmux-replacement-setup.sh
            else
                echo -e "${RED}Setup script not found${NC}"
            fi
            ;;
        4)
            echo -e "\n${BOLD}Recommended tools to install:${NC}\n"
            echo "  brew install fzf      # Interactive fuzzy finder"
            echo "  brew install htop     # Process monitor"
            echo "  brew install bat      # Better cat"
            echo "  brew install ripgrep  # Fast search"
            echo
            read -p "Run brew install commands? [y/N] " confirm
            if [[ "$confirm" =~ ^[Yy]$ ]]; then
                for tool in fzf htop bat ripgrep; do
                    brew install $tool
                done
            fi
            ;;
        5)
            return
            ;;
    esac
    
    [[ $choice == 5 ]] || { echo; read -p "Press Enter to continue..."; }
}

# Main loop
main() {
    while true; do
        show_header
        show_status
        show_main_menu
        
        read -p "$(echo -e ${BOLD}Enter choice [1-14/Q]: ${NC})" choice
        
        case $choice in
            1)
                session_menu create
                ;;
            2)
                session_menu list
                ;;
            3)
                session_menu picker
                ;;
            4)
                session_menu kill
                ;;
            5)
                session_menu status
                ;;
            6)
                workspace_menu
                ;;
            7)
                workspace_menu
                ;;
            8)
                clear
                echo -e "${BOLD}Development Presets:${NC}\n"
                echo "  1) Web Development"
                echo "  2) API Development"
                echo "  3) Database Session"
                echo "  4) Back"
                read -p "Choice: " preset
                case $preset in
                    1) workspace_menu ;;
                    2) workspace_menu ;;
                    3) shpool attach database --create-if-not-exists ;;
                esac
                ;;
            9)
                recording_menu
                ;;
            10)
                config_menu
                ;;
            11)
                install_menu
                ;;
            12)
                help_menu
                ;;
            13)
                diagnostics_menu
                ;;
            14)
                clear
                echo -e "${BOLD}Documentation:${NC}\n"
                echo "  README.md - Main documentation"
                echo "  documentation/ - Detailed guides"
                echo ""
                read -p "Open README in less? [Y/n] " open
                [[ "$open" =~ ^[Nn]$ ]] || less README.md
                ;;
            [Qq])
                echo -e "\n${GREEN}Thanks for using Shpool Session Manager!${NC}\n"
                exit 0
                ;;
            *)
                echo -e "\n${RED}Invalid choice. Please try again.${NC}"
                sleep 1
                ;;
        esac
    done
}

# Start the menu
main "$@"