-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local platform = require("config.platform")

-- Paste over a visual selection without replacing the clipboard
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without replacing clipboard" })

-- ctrl+h/j/k/l: LazyVim's defaults move between splits; inside Rex they also
-- cross into neighbouring Rex panes.
if platform.in_rex then
	require("platform.rex").setup()
end
