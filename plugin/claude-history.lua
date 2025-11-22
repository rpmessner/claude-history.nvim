-- claude-history.nvim - Automatic initialization
-- This file is automatically sourced by Neovim when the plugin loads

-- Only load once
if vim.g.loaded_claude_history then
  return
end
vim.g.loaded_claude_history = true

-- Setup tracking and commands
require("claude-history.tracker").setup()
require("claude-history.commands").setup()
