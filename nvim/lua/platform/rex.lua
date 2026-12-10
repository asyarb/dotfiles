-- Rex terminal: move between Vim splits and, at the edge of Vim, hand off so
-- focus moves to the neighbouring Rex pane. Rex's init.lua (macos/rex.lua)
-- passes ctrl+h/j/k/l through to Vim while Vim is focused.
local M = {}

function M.setup()
	local rex_bin = (vim.env.REX_BIN_DIR and vim.env.REX_BIN_DIR .. "/rex") or "rex"

	local function navigate(wincmd, rex_direction)
		local win = vim.api.nvim_get_current_win()
		vim.cmd("wincmd " .. wincmd)
		if vim.api.nvim_get_current_win() ~= win then
			return
		end
		vim.system({ rex_bin, "focus", rex_direction }, { text = true }, function(result)
			if result.code ~= 0 then
				vim.schedule(function()
					vim.notify("rex focus " .. rex_direction .. " failed: " .. (result.stderr or ""), vim.log.levels.WARN)
				end)
			end
		end)
	end

	for key, dir in pairs({ h = { "h", "left" }, j = { "j", "down" }, k = { "k", "up" }, l = { "l", "right" } }) do
		vim.keymap.set("n", "<C-" .. key .. ">", function()
			navigate(dir[1], dir[2])
		end, { desc = "Go to " .. dir[2] .. " split or pane" })
	end
end

return M
