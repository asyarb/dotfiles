-- Ghostty on Hyprland (Omarchy): move focus to the neighbouring Ghostty split.
-- Ghostty has no command for this, so Hyprland presses the ctrl+alt+arrow
-- chord that omarchy/ghostty/config binds to goto_split. Down and up are sent
-- separately, as Omarchy does, to avoid stuck synthetic keys.
local M = {}

local arrows = { left = "Left", down = "Down", up = "Up", right = "Right" }

function M.focus(direction)
	local lua = ([[
local key = { mods = "CTRL ALT", key = "%s" }
hl.dispatch(hl.dsp.send_key_state({ mods = key.mods, key = key.key, state = "down" }))
hl.timer(function()
  hl.dispatch(hl.dsp.send_key_state({ mods = key.mods, key = key.key, state = "up" }))
end, { timeout = 50, type = "oneshot" })]]):format(arrows[direction])
	require("platform.navigate").run({ "hyprctl", "eval", lua })
end

return M
