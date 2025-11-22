# claude-history.nvim

A Neovim plugin that tracks and visualizes Claude Code activity across sessions with a sophisticated multi-pane interface.

## Features

- **Session Tracking**: Automatically captures all Claude Code activity per project directory
- **Multi-Pane UI**: Browse sessions, entries, and live diff previews simultaneously
- **Persistent Storage**: History survives Neovim restarts (saved to `~/.local/share/nvim/claude-history/`)
- **Directory-Scoped**: Each project maintains separate, isolated history
- **Comprehensive Tracking**:
  - Shell commands executed by Claude
  - File edits with full before/after diffs
  - MCP tool invocations
  - File operations (opens, saves)

## Demo

```
┌──────────────────┬─────────────────────────┐
│   Sessions List  │   Bash Commands &       │
│   (30% width)    │   File Edits            │
│                  │   (70% width)           │
│   • Session 1    │   (for selected session)│
│   • Session 2    │                         │
│   • Session 3    │   • git status          │
│                  │   • [Edit] foo.lua      │
│                  │   • task -l             │
│                  │                         │
└──────────────────┴─────────────────────────┘
│   Diff Preview (40% height)                │
│   (auto-updates as you navigate)           │
└────────────────────────────────────────────┘
```

## Requirements

- Neovim >= 0.10.0
- [claudecode.nvim](https://github.com/coder/claudecode.nvim) - The Claude Code plugin
- [snacks.nvim](https://github.com/folke/snacks.nvim) - For the multi-pane UI

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "rpmessner/claude-history.nvim",
  dependencies = {
    "coder/claudecode.nvim",
    "folke/snacks.nvim",
  },
  config = function()
    -- Setup history tracking
    require("claude-history.tracker").setup()
    require("claude-history.commands").setup()
  end,
  keys = {
    { "<leader>ah", "<cmd>ClaudeHistory<cr>", desc = "Claude [H]istory (current session)" },
    { "<leader>aH", "<cmd>ClaudeHistoryAll<cr>", desc = "Claude [H]istory (all sessions)" },
  },
}
```

### Manual Installation

1. Clone this repository into your Neovim plugin directory:
```bash
git clone https://github.com/rpmessner/claude-history.nvim ~/.local/share/nvim/site/pack/plugins/start/claude-history.nvim
```

2. Add to your Neovim config:
```lua
-- In your init.lua or after/plugin/claude-history.lua
require("claude-history.tracker").setup()
require("claude-history.commands").setup()

-- Add keybindings
vim.keymap.set("n", "<leader>ah", "<cmd>ClaudeHistory<cr>", { desc = "Claude History (current)" })
vim.keymap.set("n", "<leader>aH", "<cmd>ClaudeHistoryAll<cr>", { desc = "Claude History (all)" })
```

## Usage

### Opening the History Viewer

- `<leader>ah` - Open history for current session
- `<leader>aH` - Open history showing all sessions
- `:ClaudeHistory` - Command version of `<leader>ah`
- `:ClaudeHistoryAll` - Command version of `<leader>aH`

### Navigation

**Sessions List (Left Pane):**
- `j/k` or `↓/↑` - Navigate sessions
- `<CR>` or `<Tab>` - Select session and jump to entries

**Entries List (Right Pane):**
- `j/k` or `↓/↑` - Navigate entries (preview auto-updates!)
- `<CR>` - Open full diff in new tab (for diffs) or open file
- `<Tab>` - Return to sessions list

**Global:**
- `q` or `<Esc>` - Close the history viewer

### Available Commands

- `:ClaudeHistory` - View current session history
- `:ClaudeHistoryAll` - View all sessions
- `:ClaudeHistoryClear` - Clear current session
- `:ClaudeHistoryClearAll` - Clear all sessions
- `:ClaudeHistoryNewSession` - Manually start a new session
- `:ClaudeHistoryInfo` - Show session information
- `:ClaudeHistorySeed` - Generate test data (for development)

## How It Works

### Session Management

- **Auto-Start**: New session begins when Claude Code terminal opens
- **Manual Start**: Use `:ClaudeHistoryNewSession` to manually create a session
- **Session ID**: Each session is identified by Unix timestamp

### Tracking Mechanism

1. **MCP Tool Interception**: Wraps `claudecode.tools.handle_invoke()` to capture all tool calls
2. **Terminal Monitoring**: Polls Claude Code terminal buffer for executed commands
3. **Diff Capture**: Records full file contents before and after edits

### Storage

- **Location**: `~/.local/share/nvim/claude-history/`
- **Format**: One JSON file per project directory
- **Naming**: `_sanitized_path.json` (e.g., `_Users_ryan_dotfiles.json`)
- **Auto-Save**: Every entry is immediately persisted to disk

### Directory Scoping

Each project directory gets its own isolated history:
- `/home/user/dotfiles` → Separate history file
- `/home/user/projects/foo` → Different history file
- Opening `<leader>ah` shows only current directory's sessions

## Entry Types

| Icon | Type | Description |
|------|------|-------------|
| 🐚 | bash | Shell command execution |
| 📝 | diff | File edit with before/after diff |
| 💾 | save | File save operation |
| 🔧 | tool | Generic MCP tool invocation |

## Configuration

The plugin works out of the box with sensible defaults. For advanced configuration, see the source files:

- `lua/claude-history/init.lua` - Core session storage and management
- `lua/claude-history/tracker.lua` - Tool interception and terminal monitoring
- `lua/claude-history/picker.lua` - Multi-pane UI implementation
- `lua/claude-history/commands.lua` - User command definitions

## Architecture

### Components

```
claude-history.nvim/
├── lua/claude-history/
│   ├── init.lua       # Session storage & management
│   ├── tracker.lua    # MCP tool interception & terminal monitoring
│   ├── picker.lua     # Multi-pane UI using Snacks.layout
│   └── commands.lua   # Vim user commands
└── doc/               # Development documentation
```

### Data Flow

1. Claude Code executes action (bash command, file edit, etc.)
2. Tracker intercepts via wrapper or terminal monitor
3. Entry created and added to current session
4. Immediately persisted to JSON file on disk
5. Available in UI via `<leader>ah`

## Known Limitations

1. **Command Detection**: Heuristic-based prompt matching may miss non-standard prompts
   - Recognized: `$`, `#`, `>`, `❯`, `➜`
   - Solution: Add custom patterns to `tracker.lua`

2. **Polling Overhead**: Terminal checked every 1 second
   - Impact: Minimal (single buffer scan)
   - Configurable in `tracker.lua`

3. **Large Diffs**: Full file contents stored in JSON
   - Impact: Negligible for typical files
   - Future: Could add compression or delta storage

4. **No Command Replay**: Can't re-execute bash commands (yet)
   - Future: Add action to insert command into terminal

## Future Enhancements

- [ ] Export history to markdown/JSON
- [ ] Search and filter capabilities
- [ ] Session comparison (diff between sessions)
- [ ] Better diff rendering with vim.diff()
- [ ] Command replay functionality
- [ ] Session notes and descriptions
- [ ] Multi-directory view option
- [ ] Statistics dashboard

## Development

### Session Documentation

See `doc/sessions/` for detailed implementation notes:
- `initial-implementation.md` - Original tracker design
- `viewer-ui.md` - First UI attempt
- `multi-pane-redesign.md` - Current multi-pane architecture

### Testing

Use `:ClaudeHistorySeed` to generate realistic test data without waiting for actual Claude activity.

### Contributing

Contributions are welcome! Please:
1. Check existing issues and PRs first
2. Follow conventional commits format
3. Add tests for new features
4. Update documentation as needed

## License

MIT

## Acknowledgements

Built with ❤️ using Claude Code itself - a meta example of the tool tracking its own development!

Special thanks to:
- [claudecode.nvim](https://github.com/coder/claudecode.nvim) - The amazing Claude Code integration
- [snacks.nvim](https://github.com/folke/snacks.nvim) - Powerful UI framework
