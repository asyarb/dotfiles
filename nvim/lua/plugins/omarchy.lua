-- Omarchy only: the active system theme plus every theme plugin Omarchy can
-- switch to. Theme hot-reload and transparency are started from
-- config/options.lua; see lua/platform/omarchy/.
if not require("config.platform").is_omarchy then
	return {}
end

local omarchy = require("platform.omarchy")

return {
	require("platform.omarchy.themes"),
	omarchy.theme_spec(),

	-- Let the status line show the terminal background, like the rest of the
	-- editor. Lualine's auto theme paints its middle sections a solid colour,
	-- so they are cleared on each theme it builds. The mode and position
	-- sections keep their colours.
	{
		"nvim-lualine/lualine.nvim",
		opts = function(_, opts)
			opts.options = opts.options or {}
			opts.options.theme = function()
				local theme = require("lualine.utils.loader").load_theme("auto")
				for _, mode in pairs(theme) do
					for _, section in ipairs({ "b", "c" }) do
						if mode[section] then
							mode[section].bg = "None"
						end
					end
				end
				return theme
			end
		end,
	},
}
