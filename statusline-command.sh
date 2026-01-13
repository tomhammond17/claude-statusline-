#!/bin/bash
# Enhanced Claude Code Statusline v2.0
# Modular design with themes, display modes, and extended metrics
#
# Environment Variables:
#   CLAUDE_STATUSLINE_MODE   - "full" (3 lines) | "compact" (2 lines) | "minimal" (1 line)
#   CLAUDE_STATUSLINE_THEME  - "dark" | "light" | "minimal" | "powerline"
#   CLAUDE_STATUSLINE_ICONS  - "unicode" | "ascii" | "nerd"
#   CLAUDE_STATUSLINE_WIDTH  - "auto" | fixed number (e.g., 120)
#   CLAUDE_STATUSLINE_FAST   - "0" | "1" (skip non-essential operations)

# ============================================================
# CONFIGURATION
# ============================================================

STATUSLINE_MODE="${CLAUDE_STATUSLINE_MODE:-full}"
STATUSLINE_THEME="${CLAUDE_STATUSLINE_THEME:-dark}"
STATUSLINE_ICONS="${CLAUDE_STATUSLINE_ICONS:-unicode}"
STATUSLINE_WIDTH="${CLAUDE_STATUSLINE_WIDTH:-auto}"
FAST_MODE="${CLAUDE_STATUSLINE_FAST:-0}"

input=$(cat)

# ============================================================
# THEME DEFINITIONS
# ============================================================

load_theme() {
  case "$STATUSLINE_THEME" in
    dark)
      # Optimized for dark terminal backgrounds
      C_DIR='\033[94m'         # Bright blue
      C_BRANCH='\033[96m'      # Cyan
      C_REMOTE='\033[95m'      # Magenta
      C_ADD='\033[92m'         # Bright green
      C_DEL='\033[91m'         # Bright red
      C_STAGED='\033[93m'      # Yellow
      C_MODIFIED='\033[33m'    # Orange
      C_UNTRACKED='\033[90m'   # Gray
      C_STASH='\033[35m'       # Purple
      C_CONFLICT='\033[91;1m'  # Bold red
      C_MODEL='\033[97m'       # Bright white
      C_TIME='\033[33m'        # Orange
      C_CACHE='\033[96m'       # Cyan
      C_DIM='\033[2m'          # Dim
      C_CTX_OK='\033[92m'      # Green
      C_CTX_WARN='\033[93m'    # Yellow
      C_CTX_CRIT='\033[91m'    # Red
      C_HEALTH_OK='\033[92m'   # Green
      C_HEALTH_WARN='\033[93m' # Yellow
      C_HEALTH_ERR='\033[91m'  # Red
      C_RESET='\033[0m'
      SEP='│'
      ;;
    light)
      # Adjusted for light terminal backgrounds
      C_DIR='\033[34m'         # Blue
      C_BRANCH='\033[36m'      # Dark cyan
      C_REMOTE='\033[35m'      # Magenta
      C_ADD='\033[32m'         # Green
      C_DEL='\033[31m'         # Red
      C_STAGED='\033[33m'      # Yellow
      C_MODIFIED='\033[33m'    # Orange
      C_UNTRACKED='\033[90m'   # Gray
      C_STASH='\033[35m'       # Purple
      C_CONFLICT='\033[31;1m'  # Bold red
      C_MODEL='\033[30m'       # Black
      C_TIME='\033[33m'        # Yellow
      C_CACHE='\033[36m'       # Cyan
      C_DIM='\033[90m'         # Gray
      C_CTX_OK='\033[32m'
      C_CTX_WARN='\033[33m'
      C_CTX_CRIT='\033[31m'
      C_HEALTH_OK='\033[32m'
      C_HEALTH_WARN='\033[33m'
      C_HEALTH_ERR='\033[31m'
      C_RESET='\033[0m'
      SEP='│'
      ;;
    minimal)
      # No colors - just structure
      C_DIR='' C_BRANCH='' C_REMOTE='' C_ADD='' C_DEL=''
      C_STAGED='' C_MODIFIED='' C_UNTRACKED='' C_STASH=''
      C_CONFLICT='' C_MODEL='' C_TIME='' C_CACHE='' C_DIM=''
      C_CTX_OK='' C_CTX_WARN='' C_CTX_CRIT=''
      C_HEALTH_OK='' C_HEALTH_WARN='' C_HEALTH_ERR=''
      C_RESET=''
      SEP='|'
      ;;
    powerline)
      # Powerline-style with backgrounds
      C_DIR='\033[48;5;24m\033[97m'     # Blue bg, white text
      C_BRANCH='\033[48;5;22m\033[97m'  # Green bg
      C_REMOTE='\033[48;5;54m\033[97m'  # Purple bg
      C_ADD='\033[92m'
      C_DEL='\033[91m'
      C_STAGED='\033[93m'
      C_MODIFIED='\033[33m'
      C_UNTRACKED='\033[90m'
      C_STASH='\033[35m'
      C_CONFLICT='\033[48;5;196m\033[97m'  # Red bg
      C_MODEL='\033[48;5;238m\033[97m'     # Gray bg
      C_TIME='\033[33m'
      C_CACHE='\033[96m'
      C_DIM='\033[2m'
      C_CTX_OK='\033[92m'
      C_CTX_WARN='\033[93m'
      C_CTX_CRIT='\033[91m'
      C_HEALTH_OK='\033[92m'
      C_HEALTH_WARN='\033[93m'
      C_HEALTH_ERR='\033[91m'
      C_RESET='\033[0m'
      SEP=''  # Powerline arrow
      ;;
    *)
      # Default to dark
      load_theme_dark
      ;;
  esac
}

# ============================================================
# ICON SETS
# ============================================================

load_icons() {
  case "$STATUSLINE_ICONS" in
    unicode)
      ICON_DIR=''
      ICON_BRANCH=''
      ICON_MODEL='◆'
      ICON_TIME='⏱'
      ICON_COST='$'
      ICON_CACHE='⚡'
      ICON_STASH='📦'
      ICON_UNTRACKED='?'
      ICON_MODIFIED='●'
      ICON_STAGED='✓'
      ICON_CONFLICT='⚠'
      ICON_REBASE='⟳'
      ICON_UP='↑'
      ICON_DOWN='↓'
      ICON_IN='↓'
      ICON_OUT='↑'
      ICON_HEALTH_OK='♥'
      ICON_HEALTH_WARN='♡'
      ICON_HEALTH_ERR='✕'
      BAR_FULL='█'
      BAR_EMPTY='░'
      ;;
    ascii)
      ICON_DIR='@'
      ICON_BRANCH='*'
      ICON_MODEL='>'
      ICON_TIME='T:'
      ICON_COST='$'
      ICON_CACHE='C:'
      ICON_STASH='S:'
      ICON_UNTRACKED='?'
      ICON_MODIFIED='M'
      ICON_STAGED='+'
      ICON_CONFLICT='!'
      ICON_REBASE='R'
      ICON_UP='^'
      ICON_DOWN='v'
      ICON_IN='<'
      ICON_OUT='>'
      ICON_HEALTH_OK='OK'
      ICON_HEALTH_WARN='--'
      ICON_HEALTH_ERR='XX'
      BAR_FULL='#'
      BAR_EMPTY='-'
      ;;
    nerd)
      ICON_DIR=''
      ICON_BRANCH=''
      ICON_MODEL=''
      ICON_TIME=''
      ICON_COST=''
      ICON_CACHE=''
      ICON_STASH=''
      ICON_UNTRACKED=''
      ICON_MODIFIED=''
      ICON_STAGED=''
      ICON_CONFLICT=''
      ICON_REBASE=''
      ICON_UP=''
      ICON_DOWN=''
      ICON_IN=''
      ICON_OUT=''
      ICON_HEALTH_OK=''
      ICON_HEALTH_WARN=''
      ICON_HEALTH_ERR=''
      BAR_FULL='█'
      BAR_EMPTY='░'
      ;;
  esac
}

# ============================================================
# JSON PARSING HELPERS (no jq dependency)
# ============================================================

json_get() {
  local key=$1
  echo "$input" | grep -o "\"$key\"[[:space:]]*:[[:space:]]*[^,}]*" | head -1 | sed 's/.*:[[:space:]]*//' | tr -d '"' | tr -d ' '
}

json_get_nested() {
  local path=$1
  local result="$input"
  for key in $(echo "$path" | tr '.' ' '); do
    result=$(echo "$result" | grep -o "\"$key\"[[:space:]]*:[[:space:]]*[^}]*" | head -1)
  done
  echo "$result" | grep -o ':[[:space:]]*"[^"]*"' | head -1 | sed 's/.*:[[:space:]]*"//' | tr -d '"'
}

json_get_num() {
  local key=$1
  local val=$(echo "$input" | grep -o "\"$key\"[[:space:]]*:[[:space:]]*[0-9.]*" | head -1 | grep -o '[0-9.]*$')
  echo "${val:-0}"
}

# ============================================================
# TERMINAL WIDTH
# ============================================================

get_terminal_width() {
  if [ "$STATUSLINE_WIDTH" = "auto" ]; then
    local width=$(tput cols 2>/dev/null)
    [ -z "$width" ] || [ "$width" -eq 0 ] && width=$(stty size 2>/dev/null | cut -d' ' -f2)
    [ -z "$width" ] || [ "$width" -eq 0 ] && width="${COLUMNS:-80}"
    echo "$width"
  else
    echo "$STATUSLINE_WIDTH"
  fi
}

# ============================================================
# DATA EXTRACTION - CLAUDE CODE JSON
# ============================================================

extract_claude_data() {
  # Workspace
  dir=$(json_get_nested "workspace.current_dir")
  [ -z "$dir" ] && dir=$(echo "$input" | grep -o '"current_dir"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*:[[:space:]]*"//' | tr -d '"')
  dir_name=$(basename "$dir" 2>/dev/null || echo "")

  # Model
  model=$(echo "$input" | grep -o '"display_name"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*:[[:space:]]*"//' | tr -d '"')
  [ -z "$model" ] && model=$(json_get "id")
  [ -z "$model" ] && model="Unknown"

  # Duration & Cost
  duration_ms=$(json_get_num "total_duration_ms")
  total_cost=$(json_get_num "total_cost_usd")

  # Tokens
  total_input=$(json_get_num "total_input_tokens")
  total_output=$(json_get_num "total_output_tokens")
  cache_read=$(json_get_num "cache_read_input_tokens")

  # Context window
  input_tokens=$(echo "$input" | grep -o '"input_tokens"[[:space:]]*:[[:space:]]*[0-9]*' | head -1 | grep -o '[0-9]*$')
  cache_creation=$(echo "$input" | grep -o '"cache_creation_input_tokens"[[:space:]]*:[[:space:]]*[0-9]*' | head -1 | grep -o '[0-9]*$')
  cache_read_usage=$(echo "$input" | grep -o '"cache_read_input_tokens"[[:space:]]*:[[:space:]]*[0-9]*' | head -1 | grep -o '[0-9]*$')
  context_size=$(echo "$input" | grep -o '"context_window_size"[[:space:]]*:[[:space:]]*[0-9]*' | head -1 | grep -o '[0-9]*$')

  # Set defaults
  input_tokens=${input_tokens:-0}
  cache_creation=${cache_creation:-0}
  cache_read_usage=${cache_read_usage:-0}
  context_size=${context_size:-0}
  total_input=${total_input:-0}
  total_output=${total_output:-0}
  cache_read=${cache_read:-0}

  # Context usage calculation
  ctx_percent=0
  ctx_remaining=100
  if [ "$context_size" -gt 0 ] 2>/dev/null; then
    local current=$((input_tokens + cache_creation + cache_read_usage))
    ctx_percent=$((current * 100 / context_size))
    ctx_remaining=$((100 - ctx_percent))
  fi

  # Cache rate
  cache_rate=0
  if [ "$total_input" -gt 0 ] 2>/dev/null; then
    cache_rate=$((cache_read * 100 / total_input))
  fi
}

# ============================================================
# DATA EXTRACTION - GIT (Enhanced)
# ============================================================

extract_git_data() {
  # Initialize all git variables
  BRANCH=""
  AHEAD=0
  BEHIND=0
  LINES_ADDED=0
  LINES_REMOVED=0
  STAGED_COUNT=0
  MODIFIED_COUNT=0
  UNTRACKED_COUNT=0
  STASH_COUNT=0
  MERGE_CONFLICT=0
  CONFLICT_FILES=0
  REBASE_IN_PROGRESS=0

  [ -z "$dir" ] && return
  cd "$dir" 2>/dev/null || return
  git rev-parse --git-dir >/dev/null 2>&1 || return

  local git_opts="-c core.useBuiltinFSMonitor=false"

  # Branch name (fast)
  BRANCH=$(git $git_opts branch --show-current 2>/dev/null)

  # Stash count (fast - local operation)
  STASH_COUNT=$(git stash list 2>/dev/null | wc -l | tr -d ' ')

  # Parse git status once for multiple values (efficient)
  local status_output=$(git $git_opts status --porcelain 2>/dev/null)
  UNTRACKED_COUNT=$(echo "$status_output" | grep -c "^??" 2>/dev/null || echo 0)
  MODIFIED_COUNT=$(echo "$status_output" | grep -c "^ M\|^M \|^ D\|^D " 2>/dev/null || echo 0)
  STAGED_COUNT=$(echo "$status_output" | grep -c "^[MADRC]" 2>/dev/null || echo 0)

  # Merge conflict detection
  if [ -f ".git/MERGE_HEAD" ]; then
    MERGE_CONFLICT=1
    CONFLICT_FILES=$(echo "$status_output" | grep -c "^UU\|^AA\|^DD" 2>/dev/null || echo 0)
  fi

  # Rebase in progress
  [ -d ".git/rebase-merge" ] || [ -d ".git/rebase-apply" ] && REBASE_IN_PROGRESS=1

  # Skip expensive operations in fast mode
  if [ "$FAST_MODE" != "1" ]; then
    # Diff stats (with timeout)
    local diff_stats=$(timeout 1s git $git_opts diff --shortstat 2>/dev/null)
    if [ -n "$diff_stats" ]; then
      LINES_ADDED=$(echo "$diff_stats" | sed -n 's/.* \([0-9]*\) insertion.*/\1/p')
      LINES_REMOVED=$(echo "$diff_stats" | sed -n 's/.* \([0-9]*\) deletion.*/\1/p')
    fi

    # Ahead/behind remote (with caching)
    if git rev-parse --abbrev-ref @{u} >/dev/null 2>&1; then
      local cache_file="/tmp/claude-git-remote-$(echo "$dir" | md5sum 2>/dev/null | cut -d' ' -f1 || echo "$dir_name")"
      local now=$(date +%s)

      if [ -f "$cache_file" ]; then
        local cache_data=$(cat "$cache_file" 2>/dev/null)
        local cache_time=$(echo "$cache_data" | head -1)
        if [ $((now - cache_time)) -lt 60 ] 2>/dev/null; then
          AHEAD=$(echo "$cache_data" | sed -n '2p')
          BEHIND=$(echo "$cache_data" | sed -n '3p')
        else
          AHEAD=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo 0)
          BEHIND=$(git rev-list --count HEAD..@{u} 2>/dev/null || echo 0)
          echo -e "$now\n$AHEAD\n$BEHIND" > "$cache_file" 2>/dev/null
        fi
      else
        AHEAD=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo 0)
        BEHIND=$(git rev-list --count HEAD..@{u} 2>/dev/null || echo 0)
        echo -e "$now\n$AHEAD\n$BEHIND" > "$cache_file" 2>/dev/null
      fi
    fi
  fi

  LINES_ADDED=${LINES_ADDED:-0}
  LINES_REMOVED=${LINES_REMOVED:-0}
}

# ============================================================
# DATA EXTRACTION - SYSTEM HEALTH
# ============================================================

extract_system_health() {
  HEALTH_STATUS="ok"
  MEM_FREE=100

  # Skip in fast mode
  [ "$FAST_MODE" = "1" ] && return

  # macOS memory pressure (cached)
  if [ "$(uname)" = "Darwin" ]; then
    local cache_file="/tmp/claude-mem-health"
    local now=$(date +%s)

    if [ -f "$cache_file" ]; then
      local cache_data=$(cat "$cache_file" 2>/dev/null)
      local cache_time=$(echo "$cache_data" | head -1)
      if [ $((now - cache_time)) -lt 30 ] 2>/dev/null; then
        MEM_FREE=$(echo "$cache_data" | sed -n '2p')
      fi
    else
      MEM_FREE=$(memory_pressure 2>/dev/null | grep "System-wide memory free percentage" | awk '{print $NF}' | tr -d '%')
      [ -n "$MEM_FREE" ] && echo -e "$now\n$MEM_FREE" > "$cache_file" 2>/dev/null
    fi

    MEM_FREE=${MEM_FREE:-100}
    if [ "$MEM_FREE" -gt 30 ] 2>/dev/null; then
      HEALTH_STATUS="ok"
    elif [ "$MEM_FREE" -gt 10 ] 2>/dev/null; then
      HEALTH_STATUS="warn"
    else
      HEALTH_STATUS="critical"
    fi
  fi
}

# ============================================================
# FORMATTING HELPERS
# ============================================================

format_tokens() {
  local tokens=$1
  tokens=${tokens:-0}
  if [ "$tokens" -ge 1000 ] 2>/dev/null; then
    awk -v t="$tokens" 'BEGIN {printf "%.1fk", t/1000}'
  else
    echo "$tokens"
  fi
}

format_cost() {
  local cost=$1
  cost=${cost:-0}
  local cost_int=$(awk -v c="$cost" 'BEGIN {printf "%d", c * 100}')
  local formatted=$(awk -v c="$cost" 'BEGIN {printf "$%.2f", c}')

  if [ "$cost_int" -lt 100 ]; then
    printf '%b%s%b' "$C_CTX_OK" "$formatted" "$C_RESET"
  elif [ "$cost_int" -lt 500 ]; then
    printf '%b%s%b' "$C_CTX_WARN" "$formatted" "$C_RESET"
  else
    printf '%b%s%b' "$C_CTX_CRIT" "$formatted" "$C_RESET"
  fi
}

format_time() {
  local ms=$1
  ms=${ms:-0}
  [ "$ms" = "0" ] || [ "$ms" = "null" ] || [ -z "$ms" ] && return

  local total_sec=$((ms / 1000))
  local hours=$((total_sec / 3600))
  local minutes=$(((total_sec % 3600) / 60))
  local seconds=$((total_sec % 60))

  if [ "$hours" -gt 0 ]; then
    echo "${hours}h ${minutes}m"
  elif [ "$minutes" -gt 0 ]; then
    echo "${minutes}m ${seconds}s"
  else
    echo "${seconds}s"
  fi
}

draw_progress_bar() {
  local used=$1
  local width=${2:-20}
  used=${used:-0}

  local filled=$((used * width / 100))
  local empty=$((width - filled))

  local remaining=$((100 - used))
  local bar_color
  if [ "$remaining" -gt 50 ]; then
    bar_color="$C_CTX_OK"
  elif [ "$remaining" -gt 20 ]; then
    bar_color="$C_CTX_WARN"
  else
    bar_color="$C_CTX_CRIT"
  fi

  local bar=""
  for ((i=0; i<filled; i++)); do bar+="$BAR_FULL"; done
  for ((i=0; i<empty; i++)); do bar+="$BAR_EMPTY"; done

  printf '%b%s%b' "$bar_color" "$bar" "$C_RESET"
}

get_ctx_color() {
  if [ "$ctx_remaining" -gt 50 ]; then
    echo "$C_CTX_OK"
  elif [ "$ctx_remaining" -gt 20 ]; then
    echo "$C_CTX_WARN"
  else
    echo "$C_CTX_CRIT"
  fi
}

# ============================================================
# LINE BUILDERS - FULL MODE (3 lines)
# ============================================================

build_line1_full() {
  local line=""

  # Directory name
  if [ -n "$dir_name" ]; then
    line=$(printf '%b%s %s%b' "$C_DIR" "$ICON_DIR" "$dir_name" "$C_RESET")
  fi

  # Branch
  if [ -n "$BRANCH" ]; then
    line="$line $(printf '%b%s%b %b%s %s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_BRANCH" "$ICON_BRANCH" "$BRANCH" "$C_RESET")"
  fi

  # Merge conflict (prominent warning)
  if [ "$MERGE_CONFLICT" -eq 1 ] 2>/dev/null; then
    line="$line $(printf '%b%s%b %b%s CONFLICT (%s)%b' "$C_DIM" "$SEP" "$C_RESET" "$C_CONFLICT" "$ICON_CONFLICT" "$CONFLICT_FILES" "$C_RESET")"
  elif [ "$REBASE_IN_PROGRESS" -eq 1 ] 2>/dev/null; then
    line="$line $(printf '%b%s%b %b%s REBASING%b' "$C_DIM" "$SEP" "$C_RESET" "$C_STAGED" "$ICON_REBASE" "$C_RESET")"
  fi

  # Ahead/behind remote
  if [ "$AHEAD" -gt 0 ] 2>/dev/null || [ "$BEHIND" -gt 0 ] 2>/dev/null; then
    local remote_status=""
    [ "$AHEAD" -gt 0 ] 2>/dev/null && remote_status="${ICON_UP}$AHEAD"
    [ "$BEHIND" -gt 0 ] 2>/dev/null && remote_status="$remote_status${ICON_DOWN}$BEHIND"
    line="$line $(printf '%b%s%b %b%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_REMOTE" "$remote_status" "$C_RESET")"
  fi

  # Diff stats (lines added/removed)
  if [ "$LINES_ADDED" -gt 0 ] 2>/dev/null || [ "$LINES_REMOVED" -gt 0 ] 2>/dev/null; then
    line="$line $(printf '%b%s%b %b+%s%b %b-%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_ADD" "$LINES_ADDED" "$C_RESET" "$C_DEL" "$LINES_REMOVED" "$C_RESET")"
  fi

  # Staged files
  if [ "$STAGED_COUNT" -gt 0 ] 2>/dev/null; then
    line="$line $(printf '%b%s%b %b%s %s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_STAGED" "$ICON_STAGED" "$STAGED_COUNT" "$C_RESET")"
  fi

  # Untracked files
  if [ "$UNTRACKED_COUNT" -gt 0 ] 2>/dev/null; then
    line="$line $(printf '%b%s%s%b' "$C_UNTRACKED" "$ICON_UNTRACKED" "$UNTRACKED_COUNT" "$C_RESET")"
  fi

  # Modified files (unstaged)
  if [ "$MODIFIED_COUNT" -gt 0 ] 2>/dev/null; then
    line="$line $(printf '%b%s%s%b' "$C_MODIFIED" "$ICON_MODIFIED" "$MODIFIED_COUNT" "$C_RESET")"
  fi

  # Stash count
  if [ "$STASH_COUNT" -gt 0 ] 2>/dev/null; then
    line="$line $(printf '%b%s%s%b' "$C_STASH" "$ICON_STASH" "$STASH_COUNT" "$C_RESET")"
  fi

  echo "$line"
}

build_line2_full() {
  local line=$(printf '%b%s %s%b' "$C_MODEL" "$ICON_MODEL" "$model" "$C_RESET")

  # Session duration
  local session_time=$(format_time "$duration_ms")
  if [ -n "$session_time" ]; then
    line="$line $(printf '%b%s%b %b%s %s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_TIME" "$ICON_TIME" "$session_time" "$C_RESET")"
  fi

  # Cost
  if [ "$total_cost" != "0" ] && [ -n "$total_cost" ]; then
    local cost_display=$(format_cost "$total_cost")
    line="$line $(printf '%b%s%b %b' "$C_DIM" "$SEP" "$C_RESET" "$cost_display")"
  fi

  # Cache rate
  if [ "$cache_rate" -gt 0 ] 2>/dev/null; then
    line="$line $(printf '%b%s%b %b%s %s%% cache%b' "$C_DIM" "$SEP" "$C_RESET" "$C_CACHE" "$ICON_CACHE" "$cache_rate" "$C_RESET")"
  fi

  echo "$line"
}

build_line3_full() {
  local ctx_color=$(get_ctx_color)
  local progress_bar=$(draw_progress_bar "$ctx_percent" 20)
  local input_fmt=$(format_tokens "$total_input")
  local output_fmt=$(format_tokens "$total_output")

  local line=$(printf '%bContext:%b [%b] %b%s%%%b' "$C_DIM" "$C_RESET" "$progress_bar" "$ctx_color" "$ctx_remaining" "$C_RESET")

  # Token counts
  if [ "$total_input" != "0" ] 2>/dev/null || [ "$total_output" != "0" ] 2>/dev/null; then
    line="$line $(printf '%b%s%b %b%s %s in%b %b/%b %b%s %s out%b' "$C_DIM" "$SEP" "$C_RESET" "$C_DIR" "$ICON_IN" "$input_fmt" "$C_RESET" "$C_DIM" "$C_RESET" "$C_DIR" "$ICON_OUT" "$output_fmt" "$C_RESET")"
  fi

  # Health indicator
  case "$HEALTH_STATUS" in
    ok)
      line="$line $(printf '%b%s%b %b%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_HEALTH_OK" "$ICON_HEALTH_OK" "$C_RESET")"
      ;;
    warn)
      line="$line $(printf '%b%s%b %b%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_HEALTH_WARN" "$ICON_HEALTH_WARN" "$C_RESET")"
      ;;
    critical)
      line="$line $(printf '%b%s%b %b%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_HEALTH_ERR" "$ICON_HEALTH_ERR" "$C_RESET")"
      ;;
  esac

  echo "$line"
}

output_full() {
  local line1=$(build_line1_full)
  local line2=$(build_line2_full)
  local line3=$(build_line3_full)

  printf '%b\n\n%b\n\n%b' "$line1" "$line2" "$line3"
}

# ============================================================
# LINE BUILDERS - COMPACT MODE (2 lines)
# ============================================================

output_compact() {
  local line1=""

  # Directory + branch
  [ -n "$dir_name" ] && line1=$(printf '%b%s %s%b' "$C_DIR" "$ICON_DIR" "$dir_name" "$C_RESET")
  [ -n "$BRANCH" ] && line1="$line1 $(printf '%b%s %s%b' "$C_BRANCH" "$ICON_BRANCH" "$BRANCH" "$C_RESET")"

  # Remote status
  local remote=""
  [ "$AHEAD" -gt 0 ] && remote="${ICON_UP}$AHEAD"
  [ "$BEHIND" -gt 0 ] && remote="$remote${ICON_DOWN}$BEHIND"
  [ -n "$remote" ] && line1="$line1 $(printf '%b%s%b' "$C_REMOTE" "$remote" "$C_RESET")"

  # Diff stats (compact)
  if [ "$LINES_ADDED" -gt 0 ] || [ "$LINES_REMOVED" -gt 0 ]; then
    line1="$line1 $(printf '%b+%s%b/%b-%s%b' "$C_ADD" "$LINES_ADDED" "$C_RESET" "$C_DEL" "$LINES_REMOVED" "$C_RESET")"
  fi

  # Staged indicator
  [ "$STAGED_COUNT" -gt 0 ] && line1="$line1 $(printf '%b%s%s%b' "$C_STAGED" "$ICON_STAGED" "$STAGED_COUNT" "$C_RESET")"

  # Model + cost
  line1="$line1 $(printf '%b%s%b %b%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_MODEL" "$model" "$C_RESET")"
  [ -n "$total_cost" ] && [ "$total_cost" != "0" ] && line1="$line1 $(format_cost "$total_cost")"
  [ "$cache_rate" -gt 0 ] && line1="$line1 $(printf '%b%s%s%%%b' "$C_CACHE" "$ICON_CACHE" "$cache_rate" "$C_RESET")"

  # Line 2: Context + tokens
  local progress_bar=$(draw_progress_bar "$ctx_percent" 15)
  local ctx_color=$(get_ctx_color)
  local input_fmt=$(format_tokens "$total_input")
  local output_fmt=$(format_tokens "$total_output")

  local line2=$(printf '[%b] %b%s%%%b' "$progress_bar" "$ctx_color" "$ctx_remaining" "$C_RESET")
  line2="$line2 $(printf '%b%s%b %s%s %s%s' "$C_DIM" "$SEP" "$C_RESET" "$ICON_IN" "$input_fmt" "$ICON_OUT" "$output_fmt")"

  printf '%b\n\n%b' "$line1" "$line2"
}

# ============================================================
# LINE BUILDERS - MINIMAL MODE (1 line)
# ============================================================

output_minimal() {
  local output=""

  [ -n "$dir_name" ] && output=$(printf '%b%s %s%b' "$C_DIR" "$ICON_DIR" "$dir_name" "$C_RESET")
  [ -n "$BRANCH" ] && output="$output $(printf '%b%s %s%b' "$C_BRANCH" "$ICON_BRANCH" "$BRANCH" "$C_RESET")"

  output="$output $(printf '%b%s%b %b%s%b' "$C_DIM" "$SEP" "$C_RESET" "$C_MODEL" "$model" "$C_RESET")"

  [ -n "$total_cost" ] && [ "$total_cost" != "0" ] && output="$output $(format_cost "$total_cost")"

  local progress_bar=$(draw_progress_bar "$ctx_percent" 10)
  local ctx_color=$(get_ctx_color)
  output="$output $(printf '%b%s%b [%b] %b%s%%%b' "$C_DIM" "$SEP" "$C_RESET" "$progress_bar" "$ctx_color" "$ctx_remaining" "$C_RESET")"

  printf '%b' "$output"
}

# ============================================================
# MAIN
# ============================================================

main() {
  # Load theme and icons
  load_theme
  load_icons

  # Extract data
  extract_claude_data
  extract_git_data
  extract_system_health

  # Output based on mode
  case "$STATUSLINE_MODE" in
    minimal)
      output_minimal
      ;;
    compact)
      output_compact
      ;;
    full|*)
      output_full
      ;;
  esac
}

main
