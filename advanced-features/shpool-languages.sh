#!/bin/bash
# Language-specific development environments for shpool

set -euo pipefail

readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly PURPLE='\033[0;35m'
readonly NC='\033[0m'

log() { echo -e "${BLUE}[LANG]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }

# Language detection
detect_language() {
    local dir="${1:-.}"
    
    [[ -f "$dir/package.json" ]] && echo "javascript" && return
    [[ -f "$dir/requirements.txt" || -f "$dir/pyproject.toml" || -f "$dir/setup.py" ]] && echo "python" && return
    [[ -f "$dir/Gemfile" || -f "$dir"/*.gemspec ]] && echo "ruby" && return
    [[ -f "$dir/go.mod" || -f "$dir"/*.go ]] && echo "go" && return
    [[ -f "$dir/Cargo.toml" || -f "$dir"/*.rs ]] && echo "rust" && return
    [[ -f "$dir/pom.xml" || -f "$dir/build.gradle" || -f "$dir"/*.java ]] && echo "java" && return
    [[ -f "$dir/composer.json" || -f "$dir"/*.php ]] && echo "php" && return
    [[ -f "$dir/mix.exs" ]] && echo "elixir" && return
    
    echo "generic"
}

# Create language-specific workspace
create_language_workspace() {
    local lang="${1:-$(detect_language)}"
    local project="${2:-$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')}"
    
    log "Creating $lang workspace for $project"
    
    case "$lang" in
        javascript|node|js)
            create_javascript_workspace "$project"
            ;;
        python|py)
            create_python_workspace "$project"
            ;;
        ruby|rb)
            create_ruby_workspace "$project"
            ;;
        go|golang)
            create_go_workspace "$project"
            ;;
        rust|rs)
            create_rust_workspace "$project"
            ;;
        java)
            create_java_workspace "$project"
            ;;
        php)
            create_php_workspace "$project"
            ;;
        elixir|ex)
            create_elixir_workspace "$project"
            ;;
        generic)
            create_generic_workspace "$project"
            ;;
        *)
            echo "Unknown language: $lang"
            echo "Supported: javascript, python, ruby, go, rust, java, php, elixir"
            return 1
            ;;
    esac
    
    success "$lang workspace ready for $project"
}

# Language-specific workspace creators
create_python_workspace() {
    local project="$1"
    
    log "Python workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Python REPL session
    shpool attach "${project}-repl" --create-if-not-exists --detach
    
    # Server/testing session  
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,repl,test}"
    shpool attach "${project}-main"
}

create_javascript_workspace() {
    local project="$1"
    
    log "JavaScript workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Dev server session
    shpool attach "${project}-server" --create-if-not-exists --detach
    
    # Test runner session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,server,test}"
    shpool attach "${project}-main"
}

create_ruby_workspace() {
    local project="$1"
    
    log "Ruby workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Rails console/server session
    shpool attach "${project}-console" --create-if-not-exists --detach
    
    # Test session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,console,test}"
    shpool attach "${project}-main"
}

create_go_workspace() {
    local project="$1"
    
    log "Go workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Build/run session
    shpool attach "${project}-build" --create-if-not-exists --detach
    
    # Test session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,build,test}"
    shpool attach "${project}-main"
}

create_rust_workspace() {
    local project="$1"
    
    log "Rust workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Cargo operations session
    shpool attach "${project}-cargo" --create-if-not-exists --detach
    
    # Test session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,cargo,test}"
    shpool attach "${project}-main"
}

create_java_workspace() {
    local project="$1"
    
    log "Java workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Build session
    shpool attach "${project}-build" --create-if-not-exists --detach
    
    # Test session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,build,test}"
    shpool attach "${project}-main"
}

create_php_workspace() {
    local project="$1"
    
    log "PHP workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Server session
    shpool attach "${project}-server" --create-if-not-exists --detach
    
    # Test session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,server,test}"
    shpool attach "${project}-main"
}

create_elixir_workspace() {
    local project="$1"
    
    log "Elixir workspace: $project"
    
    # Main editor session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # IEx session
    shpool attach "${project}-iex" --create-if-not-exists --detach
    
    # Test session
    shpool attach "${project}-test" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,iex,test}"
    shpool attach "${project}-main"
}

create_generic_workspace() {
    local project="$1"
    
    log "Generic workspace: $project"
    
    # Main session
    shpool attach "${project}-main" --create-if-not-exists --detach
    
    # Build session
    shpool attach "${project}-build" --create-if-not-exists --detach
    
    echo "Sessions created: ${project}-{main,build}"
    shpool attach "${project}-main"
}

# Main command interface
show_help() {
    echo "Language-specific workspace creator"
    echo ""
    echo "Usage: lang [COMMAND] [PROJECT]"
    echo ""
    echo "Commands:"
    echo "  auto                 - Auto-detect language and create workspace"
    echo "  list                 - List supported languages"
    echo "  <language> [project] - Create workspace for specific language"
    echo ""
    echo "Supported languages:"
    echo "  javascript, python, ruby, go, rust, java, php, elixir, generic"
    echo ""
    echo "Examples:"
    echo "  lang auto                    # Auto-detect from current directory"
    echo "  lang python myapi           # Create Python workspace"
    echo "  lang javascript web-app     # Create JavaScript workspace"
}

# Main interface
lang() {
    case "${1:-help}" in
        auto)
            create_language_workspace
            ;;
        list)
            echo "Supported languages: javascript, python, ruby, go, rust, java, php, elixir"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            local lang="$1"
            local project="$2"
            if [[ -n "$lang" ]]; then
                create_language_workspace "$lang" "$project"
            else
                show_help
            fi
            ;;
    esac
}

# Convenience aliases
alias pywork='lang python'
alias jswork='lang javascript'
alias gowork='lang go'
alias rustwork='lang rust'

# Auto-detect current directory language
auto_detect() {
    local detected
    detected=$(detect_language)
    echo "Detected language: $detected"
    [[ "$detected" != "generic" ]] && create_language_workspace "$detected"
}

# Make functions available
export -f create_language_workspace detect_language lang
export -f create_python_workspace create_javascript_workspace create_ruby_workspace
export -f create_go_workspace create_rust_workspace create_java_workspace 
export -f create_php_workspace create_elixir_workspace create_generic_workspace

success "Language workspaces loaded! Use 'lang' for help."
