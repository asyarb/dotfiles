-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local platform = require("config.platform")

-- Paste over a visual selection without replacing the clipboard
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without replacing clipboard" })

-- ctrl+h/j/k/l: LazyVim's defaults move between splits; inside Rex or Ghostty
-- they also cross into the terminal's neighbouring panes.
local terminal = platform.in_rex and require("platform.rex")
	or platform.in_ghostty_hyprland and require("platform.ghostty")
if terminal then
	require("platform.navigate").setup(terminal.focus)
end
