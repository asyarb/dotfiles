-- Omarchy integration: follow the system theme (including live switches) and
-- keep the editor background transparent like the rest of the desktop.
-- Adapted from omarchy-nvim's omarchy-theme-hotreload.lua and transparency.lua.
local platform = require("config.platform")

local M = {}

---@return LazySpec[] the active Omarchy theme's plugin spec, or {} if there is none
function M.theme_spec()
	local file = platform.omarchy_theme_file()
	if not file then
		return {}
	end
	local ok, spec = pcall(dofile, file)
	if not ok or type(spec) ~= "table" then
		vim.notify("Omarchy theme failed to load: " .. tostring(spec), vim.log.levels.WARN)
		return {}
	end
	return spec
end

-- Re-read the theme spec and apply its colorscheme without restarting.
local function apply_theme()
	local theme_spec = M.theme_spec()
	local Config = require("lazy.core.config")

	local theme_plugin
	for _, spec in ipairs(theme_spec) do
		if spec[1] and spec[1] ~= "LazyVim/LazyVim" then
			theme_plugin = Config.plugins[spec.name or spec[1]:match("[^/]+$")]
			break
		end
	end

	local colorscheme
	for _, spec in ipairs(theme_spec) do
		if spec[1] == "LazyVim/LazyVim" and spec.opts and spec.opts.colorscheme then
			colorscheme = spec.opts.colorscheme
			break
		end
	end
	if not colorscheme then
		return
	end

	vim.cmd("highlight clear")
	if vim.fn.exists("syntax_on") == 1 then
		vim.cmd("syntax reset")
	end
	-- Light themes set this back to light themselves.
	vim.o.background = "dark"

	if theme_plugin then
		-- Drop the plugin's cached modules so its new opts take effect.
		require("lazy.core.util").walkmods(theme_plugin.dir .. "/lua", function(modname)
			package.loaded[modname] = nil
			package.preload[modname] = nil
		end)
	end

	-- A theme plugin that is already loaded (e.g. two themes built on aether)
	-- must be fully reloaded for setup() to rerun with the new opts.
	if theme_plugin and theme_plugin._.loaded then
		require("lazy.core.loader").reload(theme_plugin)
	else
		require("lazy.core.loader").colorscheme(colorscheme)
	end

	vim.defer_fn(function()
		pcall(vim.cmd.colorscheme, colorscheme) -- fires ColorScheme, which reapplies transparency
		vim.api.nvim_exec_autocmds("VimEnter", { modeline = false })
		vim.cmd("redraw!")
	end, 5)
end

-- lazy.nvim only watches files under lua/plugins, and the theme file lives in
-- Omarchy's state dir, so poll it the same way lazy polls specs (every 2s).
local function watch_theme_file()
	local function signature()
		local file = platform.omarchy_theme_file()
		local stat = file and vim.uv.fs_stat(file)
		return stat and table.concat({ file, stat.size, stat.mtime.sec, stat.mtime.nsec }, ":") or ""
	end

	local last = signature()
	local timer = assert(vim.uv.new_timer())
	timer:start(2000, 2000, function()
		local current = signature()
		if current == last then
			return
		end
		last = current
		vim.schedule(function()
			-- Rebuild the plugin spec from the new theme file, then apply it.
			require("lazy.core.plugin").load()
			vim.api.nvim_exec_autocmds("User", { pattern = "LazyRender", modeline = false })
			apply_theme()
		end)
	end)
end

function M.setup()
	local transparency = require("platform.omarchy.transparency")
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("omarchy_transparency", { clear = true }),
		callback = transparency.apply,
	})
	if vim.g.colors_name then
		transparency.apply()
	end

	watch_theme_file()
end

return M
