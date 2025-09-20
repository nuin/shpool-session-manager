#!/bin/bash
# Launcher for shpool session manager

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly RED='\033[0;31m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Detect current directory
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Quick check if shpool is installed
check_shpool() {
    if ! command -v shpool &>/dev/null; then
        echo -e "${RED}╔══════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${RED}║                    SHPOOL NOT INSTALLED                      ║${NC}"
        echo -e "${RED}╚══════════════════════════════════════════════════════════════╝${NC}"
        echo
        echo -e "${YELLOW}Shpool is not installed on your system.${NC}"
        echo
        echo "Would you like to:"
        echo "  1) Run automatic installation"
        echo "  2) View installation instructions"
        echo "  3) Exit"
        echo
        read -p "Choice [1-3]: " choice
        
        case $choice in
            1)
                if [[ -f "$SCRIPT_DIR/install.sh" ]]; then
                    bash "$SCRIPT_DIR/install.sh"
                    echo
                    echo -e "${GREEN}Installation complete! Please restart your shell.${NC}"
                    echo "Run: source ~/.bashrc (or ~/.zshrc)"
                    exit 0
                else
                    echo -e "${RED}install.sh not found${NC}"
                    exit 1
                fi
                ;;
            2)
                echo
                echo "To install shpool manually:"
                echo "  1. Download from: https://github.com/shell-pool/shpool/releases"
                echo "  2. Or use cargo: cargo install shpool"
                echo "  3. Or run: ./install.sh"
                exit 0
                ;;
            3)
                exit 0
                ;;
        esac
    fi
}

# Show quick start guide
show_quick_start() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                 SHPOOL QUICK START GUIDE                     ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    echo -e "${BOLD}Welcome to Shpool Session Manager!${NC}"
    echo
    echo "Choose how to start:"
    echo
    echo -e "  ${GREEN}1${NC}) ${BOLD}Interactive Menu${NC} - Full graphical menu system"
    echo "     Navigate all features with an easy-to-use interface"
    echo
    echo -e "  ${GREEN}2${NC}) ${BOLD}Quick Session${NC} - Jump straight into a session"
    echo "     Create or attach to a session immediately"
    echo
    echo -e "  ${GREEN}3${NC}) ${BOLD}Workspace Setup${NC} - Create a development workspace"
    echo "     Set up multiple sessions for your project"
    echo
    echo -e "  ${GREEN}4${NC}) ${BOLD}Command Line${NC} - View available commands"
    echo "     See all command-line options and shortcuts"
    echo
    echo -e "  ${GREEN}5${NC}) ${BOLD}Installation${NC} - Set up or update the system"
    echo "     Install shpool and configure your environment"
    echo
    echo -e "  ${GREEN}Q${NC}) ${BOLD}Quit${NC}"
    echo
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo
}

# Show command reference
show_commands() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                   COMMAND REFERENCE                          ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
    echo -e "${BOLD}Core Commands:${NC}"
    echo -e "  ${GREEN}sp [name]${NC}      - Create/attach to session"
    echo -e "  ${GREEN}spl${NC}            - List all sessions"
    echo -e "  ${GREEN}spk <name>${NC}     - Kill a session"
    echo -e "  ${GREEN}sps${NC}            - Interactive session picker (requires fzf)"
    echo -e "  ${GREEN}spst${NC}           - Enhanced status display"
    echo
    echo -e "${BOLD}Workspace Commands:${NC}"
    echo -e "  ${GREEN}workspace${NC}      - Create multi-session workspace"
    echo -e "  ${GREEN}spgit${NC}          - Git branch-aware sessions"
    echo -e "  ${GREEN}lang auto${NC}      - Auto-detect language and create workspace"
    echo
    echo -e "${BOLD}Advanced Commands:${NC}"
    echo -e "  ${GREEN}spr record${NC}     - Record terminal session"
    echo -e "  ${GREEN}sp-tui${NC}         - Text-based UI"
    echo -e "  ${GREEN}sp-config${NC}      - Configuration management"
    echo
    echo -e "${BOLD}Quick Access:${NC}"
    echo -e "  ${GREEN}./menu.sh${NC}      - Interactive menu system"
    echo -e "  ${GREEN}./start.sh${NC}     - This launcher"
    echo -e "  ${GREEN}./install.sh${NC}   - Installation script"
    echo
    read -p "Press Enter to return to menu..."
}

# Create quick session
quick_session() {
    echo
    read -p "Session name (leave empty for current directory): " name
    if [[ -z "$name" ]]; then
        name=$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
    fi
    
    echo -e "\n${GREEN}Creating/attaching to session: $name${NC}"
    
    if command -v shpool &>/dev/null; then
        shpool attach "$name" --create-if-not-exists
    else
        echo -e "${RED}Error: shpool not installed${NC}"
        echo "Run: ./install.sh"
    fi
}

# Create workspace
create_workspace() {
    echo
    echo "Workspace Options:"
    echo "  1) Generic project workspace"
    echo "  2) Auto-detect language from current directory"
    echo "  3) Specific language workspace"
    echo "  4) Cancel"
    echo
    read -p "Choice [1-4]: " choice
    
    case $choice in
        1)
            read -p "Project name (leave empty for current directory): " project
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
            elif [[ -f "$SCRIPT_DIR/advanced-features/shpool-languages.sh" ]]; then
                source "$SCRIPT_DIR/advanced-features/shpool-languages.sh"
                lang auto
            else
                echo -e "${RED}Language detection not available${NC}"
                echo "Run: ./install.sh --full"
            fi
            ;;
        3)
            echo
            echo "Select language:"
            echo "  1) Python"
            echo "  2) JavaScript/Node"
            echo "  3) Go"
            echo "  4) Rust"
            echo "  5) Ruby"
            echo "  6) Cancel"
            read -p "Choice [1-6]: " lang_choice
            
            local langs=("python" "javascript" "go" "rust" "ruby")
            if [[ $lang_choice -ge 1 && $lang_choice -le 5 ]]; then
                local lang="${langs[$((lang_choice-1))]}"
                read -p "Project name: " project
                project="${project:-$(basename "$PWD")}"
                
                if [[ -f "$HOME/.local/bin/sp-lang" ]]; then
                    "$HOME/.local/bin/sp-lang" "$lang" "$project"
                else
                    echo -e "${RED}Language workspaces not installed${NC}"
                fi
            fi
            ;;
        4)
            return
            ;;
    esac
}

# Main launcher loop
main() {
    # Initial check
    check_shpool
    
    while true; do
        show_quick_start
        
        read -p "$(echo -e "${BOLD}Your choice: ${NC}")" choice
        
        case $choice in
            1)
                # Launch interactive menu
                if [[ -f "$SCRIPT_DIR/menu.sh" ]]; then
                    bash "$SCRIPT_DIR/menu.sh"
                else
                    echo -e "${RED}menu.sh not found${NC}"
                    sleep 2
                fi
                ;;
            2)
                # Quick session
                quick_session
                break
                ;;
            3)
                # Workspace setup
                create_workspace
                ;;
            4)
                # Show commands
                show_commands
                ;;
            5)
                # Installation
                if [[ -f "$SCRIPT_DIR/install.sh" ]]; then
                    bash "$SCRIPT_DIR/install.sh"
                    echo
                    echo -e "${GREEN}Please restart your shell or run:${NC}"
                    echo "  source ~/.bashrc (or ~/.zshrc)"
                    echo
                    read -p "Press Enter to continue..."
                else
                    echo -e "${RED}install.sh not found${NC}"
                    sleep 2
                fi
                ;;
            [Qq])
                echo -e "\n${GREEN}Goodbye!${NC}\n"
                exit 0
                ;;
            *)
                echo -e "\n${RED}Invalid choice${NC}"
                sleep 1
                ;;
        esac
    done
}

# Handle command line arguments
case "${1:-}" in
    menu)
        bash "$SCRIPT_DIR/menu.sh"
        ;;
    install)
        bash "$SCRIPT_DIR/install.sh" "${@:2}"
        ;;
    help|--help|-h)
        show_commands
        ;;
    session|quick)
        quick_session
        ;;
    workspace)
        create_workspace
        ;;
    *)
        main
        ;;
esac