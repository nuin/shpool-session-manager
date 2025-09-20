#!/bin/bash
# Simple session recording for shpool

set -euo pipefail

readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

readonly RECORD_DIR="$HOME/.shpool-recordings"

log() { echo -e "${BLUE}[RECORD]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }

# Ensure recording directory exists
mkdir -p "$RECORD_DIR"

# Record a session
record_session() {
    local session_name="${1:-$(date +%Y%m%d-%H%M%S)}"
    local record_file="$RECORD_DIR/${session_name}.typescript"
    
    log "Starting recording: $session_name"
    log "Output: $record_file"
    log "Press Ctrl+D to stop recording"
    echo ""
    
    # Use script command (universally available)
    if script "$record_file" >/dev/null 2>&1; then
        success "Recording saved: $record_file"
        echo "$session_name:$(date):$(stat -f%z "$record_file" 2>/dev/null || stat -c%s "$record_file" 2>/dev/null)" >> "$RECORD_DIR/index"
    else
        error "Recording failed"
        return 1
    fi
}

# List recordings
list_recordings() {
    log "Available recordings:"
    echo ""
    
    if [[ -f "$RECORD_DIR/index" ]]; then
        while IFS=: read -r name date size; do
            printf "  %-20s %-20s %s bytes\n" "$name" "$date" "$size"
        done < "$RECORD_DIR/index"
    else
        ls -1 "$RECORD_DIR"/*.typescript 2>/dev/null | while read -r file; do
            [[ -f "$file" ]] && echo "  • $(basename "$file" .typescript)"
        done || echo "  No recordings found"
    fi
}

# Replay a recording
replay_session() {
    local session_name="$1"
    
    if [[ -z "$session_name" ]]; then
        error "Usage: replay_session <session-name>"
        list_recordings
        return 1
    fi
    
    local record_file="$RECORD_DIR/${session_name}.typescript"
    
    if [[ -f "$record_file" ]]; then
        log "Replaying session: $session_name"
        cat "$record_file"
    else
        error "Recording not found: $session_name"
        list_recordings
        return 1
    fi
}

# Clean old recordings
clean_recordings() {
    local days="${1:-7}"
    
    log "Cleaning recordings older than $days days..."
    
    local count=0
    find "$RECORD_DIR" -name "*.typescript" -mtime +$days -delete 2>/dev/null && count=$((count + 1))
    
    # Update index
    [[ -f "$RECORD_DIR/index" ]] && {
        local temp_index
        temp_index=$(mktemp)
        while IFS=: read -r name date size; do
            [[ -f "$RECORD_DIR/${name}.typescript" ]] && echo "$name:$date:$size"
        done < "$RECORD_DIR/index" > "$temp_index"
        mv "$temp_index" "$RECORD_DIR/index"
    }
    
    success "Cleaned up old recordings"
}

# Main interface
spr() {
    case "${1:-help}" in
        record|rec)
            record_session "${2:-}"
            ;;
        list|ls)
            list_recordings
            ;;
        play|replay)
            replay_session "${2:-}"
            ;;
        clean)
            clean_recordings "${2:-}"
            ;;
        help|*)
            echo "Session Recording Commands:"
            echo "  spr record [name]  - Start recording"
            echo "  spr list          - List recordings"  
            echo "  spr play <name>   - Replay recording"
            echo "  spr clean [days]  - Clean old recordings"
            ;;
    esac
}

# Aliases
alias sprec='spr record'
alias spplay='spr play'
alias splist='spr list'

# Export functions
export -f record_session list_recordings replay_session clean_recordings spr

success "Session recording loaded! Use 'spr' for help."
