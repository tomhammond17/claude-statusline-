# Claude Code Statusline

An enhanced statusline script for [Claude Code](https://claude.ai/claude-code) that displays rich contextual information about your session, git repository, and system health.

## Features

- **Multiple Display Modes**: Full (3 lines), Compact (2 lines), or Minimal (1 line)
- **Theme Support**: Dark, Light, Minimal (no colors), and Powerline styles
- **Icon Sets**: Unicode, ASCII, or Nerd Fonts
- **Git Integration**: Branch, remote status, diff stats, staged/modified/untracked files, stash count, merge conflicts, rebase detection
- **Session Metrics**: Model name, session duration, cost tracking, token counts
- **Context Window**: Visual progress bar showing remaining context capacity
- **Cache Statistics**: Shows cache hit rate for optimized API usage
- **System Health**: Memory pressure monitoring (macOS)
- **Performance Optimized**: Fast mode option, caching for expensive operations

## Installation

1. Copy `statusline-command.sh` to your Claude configuration directory:

```bash
cp statusline-command.sh ~/.claude/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh
```

2. Configure Claude Code to use the statusline by adding to your `~/.claude/settings.json`:

```json
{
  "statusline": {
    "command": "~/.claude/statusline-command.sh"
  }
}
```

## Configuration

Configure the statusline using environment variables. Add these to your shell profile (`.bashrc`, `.zshrc`, etc.):

### Display Mode

```bash
export CLAUDE_STATUSLINE_MODE="full"  # Options: full, compact, minimal
```

| Mode | Lines | Description |
|------|-------|-------------|
| `full` | 3 | Complete information with all metrics |
| `compact` | 2 | Condensed view with essential info |
| `minimal` | 1 | Single line with key metrics only |

### Theme

```bash
export CLAUDE_STATUSLINE_THEME="dark"  # Options: dark, light, minimal, powerline
```

| Theme | Description |
|-------|-------------|
| `dark` | Bright colors optimized for dark terminal backgrounds |
| `light` | Adjusted colors for light terminal backgrounds |
| `minimal` | No colors, structure only |
| `powerline` | Powerline-style with background colors |

### Icon Set

```bash
export CLAUDE_STATUSLINE_ICONS="unicode"  # Options: unicode, ascii, nerd
```

| Set | Description |
|-----|-------------|
| `unicode` | Standard Unicode symbols (default) |
| `ascii` | ASCII-only characters for maximum compatibility |
| `nerd` | Nerd Font icons (requires [Nerd Fonts](https://www.nerdfonts.com/)) |

### Width

```bash
export CLAUDE_STATUSLINE_WIDTH="auto"  # Options: auto, or fixed number (e.g., 120)
```

### Fast Mode

Skip non-essential operations for better performance:

```bash
export CLAUDE_STATUSLINE_FAST="1"  # Options: 0 (default), 1
```

## Display Information

### Line 1 - Git Status (Full Mode)
- Directory name
- Current branch
- Merge conflict / rebase status
- Ahead/behind remote (↑↓)
- Lines added/removed (+/-)
- Staged files count
- Untracked files count
- Modified files count
- Stash count

### Line 2 - Session Info (Full Mode)
- Model name
- Session duration
- Total cost (color-coded: green < $1, yellow < $5, red >= $5)
- Cache hit rate

### Line 3 - Context & Health (Full Mode)
- Context window usage (visual progress bar)
- Remaining context percentage (color-coded)
- Input/output token counts
- System health indicator

## Example Output

### Full Mode (Dark Theme)
```
 my-project │  main │ ↑2 │ +45 -12 │ ✓ 3 │ ?2 │ ●1

◆ Claude Opus 4 │ ⏱ 5m 32s │ $0.45 │ ⚡ 78% cache

Context: [████████████░░░░░░░░] 62% │ ↓ 12.5k in │ ↑ 3.2k out │ ♥
```

### Compact Mode
```
 my-project  main ↑2 +45/-12 ✓3 │ Claude Opus 4 $0.45 ⚡78%

[███████████████░░░░░] 62% │ ↓12.5k ↑3.2k
```

### Minimal Mode
```
 my-project  main │ Claude Opus 4 $0.45 │ [██████████] 62%
```

## Color Coding

### Context Remaining
- **Green**: > 50% remaining
- **Yellow**: 20-50% remaining
- **Red**: < 20% remaining

### Cost
- **Green**: < $1.00
- **Yellow**: $1.00 - $4.99
- **Red**: >= $5.00

### System Health
- **♥** (Green): System healthy
- **♡** (Yellow): Memory pressure warning
- **✕** (Red): Critical memory pressure

## Requirements

- Bash 4.0+
- Git (for repository information)
- macOS or Linux
- Terminal with color support (for themed output)
- [Nerd Fonts](https://www.nerdfonts.com/) (optional, for `nerd` icon set)

## Performance Notes

- Git remote status is cached for 60 seconds to avoid repeated network calls
- Memory health checks are cached for 30 seconds
- Use `CLAUDE_STATUSLINE_FAST=1` to skip expensive operations (diff stats, remote status)
- The script uses built-in bash JSON parsing to avoid `jq` dependency

## License

MIT License - feel free to modify and distribute.

## Contributing

Contributions are welcome! Feel free to submit issues and pull requests.
