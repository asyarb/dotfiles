-- ctrl+h/j/k/l in Ghostty, like vim-tmux-navigator (and the Rex setup in
-- macos/rex.lua): the split's program gets the key when it can use it,
-- otherwise focus moves to the neighbouring Ghostty split.
--
-- Ghostty can't tell what runs in a split, but its window title follows the
-- focused split (Ghostty's shell integration, loaded in omarchy/.zshrc):
--   * idle prompt: the directory (~/Work, /tmp, …/a/b/c). zsh gets the key
--     and moves focus itself, and fzf opened from the prompt keeps the key.
--   * nvim/vim or fzf running: the key goes to it. nvim moves between its own
--     windows and hands off at its edge (nvim lua/platform/ghostty.lua).
--   * anything else (dev servers, lazygit, htop): focus moves.
-- Focus moves by pressing ctrl+alt+arrow, which omarchy/ghostty/config binds
-- to goto_split. The bindings are only active while Ghostty is focused.

local GHOSTTY = "com.mitchellh.ghostty"

local keeps_keys = {
	vi = true, vim = true, nvim = true, view = true, lvim = true,
	vimdiff = true, nvimdiff = true, fzf = true,
}

-- Press and release separately, as Omarchy does, to avoid stuck synthetic keys.
-- Keys sent this way reach the window without triggering Hyprland's bindings.
local function press(mods, key)
	hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
	hl.timer(function()
		hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
	end, { timeout = 50, type = "oneshot" })
end

local function program_wants_keys(title)
	if title == "" or title:find("^[~/]") or title:find("^…/") then
		return true -- idle prompt
	end
	for word in title:gmatch("[^%s/]+") do
		if keeps_keys[word:lower()] then
			return true
		end
	end
	return false
end

local binds = {}

for key, arrow in pairs({ H = "Left", J = "Down", K = "Up", L = "Right" }) do
	binds[#binds + 1] = hl.bind("CTRL + " .. key, function()
		local window = hl.get_active_window()
		if window and window.class == GHOSTTY and not program_wants_keys(window.title or "") then
			press("CTRL ALT", arrow)
		else
			press("CTRL", key)
		end
	end, { description = "Ghostty: go to " .. arrow:lower() .. " split or send to program" })
end

local function follow_focus(window)
	local enabled = window ~= nil and window.class == GHOSTTY
	for _, bind in ipairs(binds) do
		bind:set_enabled(enabled)
	end
end

hl.on("window.active", follow_focus)
follow_focus(hl.get_active_window())
