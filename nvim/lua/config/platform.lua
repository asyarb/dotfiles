-- Where this Neovim is running. Platform-specific setup lives in lua/platform/
-- and is switched on from here, so the rest of the config stays portable.
local M = {}

local home = vim.env.HOME or vim.fn.expand("~")

M.is_mac = vim.fn.has("mac") == 1
M.is_linux = vim.fn.has("linux") == 1
M.is_wsl = vim.fn.has("wsl") == 1

-- Rex terminal sets REX_BLOCK in the shells it starts.
M.in_rex = vim.env.REX_BLOCK ~= nil

-- Ghostty running locally under Hyprland (not over SSH, where Hyprland is out of reach).
M.in_ghostty_hyprland = vim.env.TERM_PROGRAM == "ghostty"
	and vim.env.HYPRLAND_INSTANCE_SIGNATURE ~= nil
	and vim.env.SSH_CONNECTION == nil

-- Omarchy 4 keeps the active theme in ~/.local/state, Omarchy 3 in ~/.config.
local omarchy_theme_dirs = {
	home .. "/.local/state/omarchy/current/theme",
	home .. "/.config/omarchy/current/theme",
}

---@return string? path to the active Omarchy theme's neovim.lua
function M.omarchy_theme_file()
	for _, dir in ipairs(omarchy_theme_dirs) do
		local file = dir .. "/neovim.lua"
		if vim.uv.fs_stat(file) then
			return file
		end
	end
end

M.is_omarchy = M.is_linux
	and (vim.fn.executable("omarchy") == 1 or vim.uv.fs_stat(omarchy_theme_dirs[1]) ~= nil or vim.uv.fs_stat(omarchy_theme_dirs[2]) ~= nil)

return M
