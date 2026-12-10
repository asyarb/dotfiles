-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Use HTML Treesitter highlighting for MJML files.
vim.filetype.add({
	extension = {
		mjml = "html",
	},
})

-- Tab size of 3.
vim.opt.tabstop = 3
vim.opt.shiftwidth = 3
vim.opt.softtabstop = 3

-- Disable animations
vim.g.snacks_animate = false

-- Softwrap lines
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true

-- Remove tab visualizations
vim.opt.list = false

-- LazyVim
vim.g.lazyvim_prettier_needs_config = true
vim.g.lazyvim_mini_snippets_in_completion = false
vim.opt_local.spell = false

-- Platform-specific setup (see lua/config/platform.lua)
local platform = require("config.platform")
if platform.is_wsl then
	require("platform.wsl").setup()
end
if platform.in_ghostty_hyprland then
	-- Put "Nvim" in the window title, so Hyprland hands ctrl+h/j/k/l to nvim
	-- even when it was started by another program, like git commit or lazygit
	-- (omarchy/hypr/ghostty.lua).
	vim.opt.title = true
end
if platform.is_omarchy then
	-- Copy/paste through tmux, SSH and herdr sessions (Omarchy's default).
	require("platform.omarchy.remote_clipboard").setup()
	-- Follow the system theme and keep the background transparent.
	require("platform.omarchy").setup()
end
