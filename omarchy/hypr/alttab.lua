-- macOS-style Alt+Tab across workspaces, drawn by the asyarb.alttab shell
-- plugin (omarchy/omarchy/plugins/asyarb.alttab). Hold Alt and tap Tab (Shift+Tab to
-- go back) to pick an app, most recently used first; letting go of Alt
-- switches to it, Alt+Escape closes the switcher without switching.
--
-- Tab presses reach the plugin as global shortcuts, so they cost no process
-- spawn. Commit and cancel go over the shell's socket (omarchy-shell): a
-- global shortcut sent from outside a key press never arrives.
--
-- Alt coming up is read from the raw key event rather than a release bind:
-- a release bind is skipped when Alt is let go before Tab, which is exactly
-- what a fast Alt+Tab does.

local ALT_KEYCODES = { [64] = true, [108] = true } -- xkb Alt_L, Alt_R

local alt_held = false
local switching = false
local cancel_bind

local function shell(command)
	hl.exec_cmd("omarchy-shell -q asyarb.alttab " .. command)
end

local function finish(command)
	if not switching then
		return
	end
	switching = false
	cancel_bind:set_enabled(false)
	shell(command)
end

local function step(name)
	return function()
		-- Bind callbacks can also arrive when Tab comes up; once Alt is gone
		-- the switch is over and must not start again.
		if not alt_held then
			return
		end
		switching = true
		cancel_bind:set_enabled(true)
		hl.dispatch(hl.dsp.global("asyarb-alttab:" .. name))
	end
end

hl.on("input.keyboard.key", function(keycode, _, state)
	if not ALT_KEYCODES[keycode] then
		return
	end
	alt_held = state == 1
	if not alt_held then
		finish("commit")
	end
end)

-- The switcher appears and goes at once instead of fading.
hl.layer_rule({ name = "asyarb-alttab", match = { namespace = "^asyarb-alttab$" }, no_anim = true })

-- Replace Omarchy's Alt+Tab window cycling.
hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")

cancel_bind = hl.bind("ALT + Escape", function()
	finish("cancel")
end, { description = "App switcher: cancel" })
cancel_bind:set_enabled(false)

hl.bind("ALT + TAB", step("next"), { repeating = true, description = "App switcher: next app" })
hl.bind("ALT + SHIFT + TAB", step("prev"), { repeating = true, description = "App switcher: previous app" })

-- The plugin focuses the chosen window through this, as
-- `hyprctl dispatch 'alttab_focus("0x…")'`, so the cursor stays where it is
-- instead of warping to the middle of the window.
function alttab_focus(address)
	return function()
		if type(address) ~= "string" or not address:match("^0x%x+$") then
			return
		end
		local window = "address:" .. address
		local saved = {
			no_warps = hl.get_config("cursor.no_warps"),
			warp_on_change_workspace = hl.get_config("cursor.warp_on_change_workspace"),
		}
		hl.config({ cursor = { no_warps = true, warp_on_change_workspace = 0 } })
		hl.dispatch(hl.dsp.focus({ window = window }))
		hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = window }))
		hl.timer(function()
			hl.config({ cursor = saved })
		end, { timeout = 200, type = "oneshot" })
	end
end
