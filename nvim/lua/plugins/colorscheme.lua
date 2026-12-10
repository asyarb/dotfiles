-- Default colorscheme. On Omarchy the system theme is used instead (plugins/omarchy.lua).
local platform = require("config.platform")
if platform.is_omarchy and platform.omarchy_theme_file() then
	return {}
end

return {
	{
		"folke/tokyonight.nvim",
		opts = { style = "night" },
	},
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = "tokyonight" },
	},
}
