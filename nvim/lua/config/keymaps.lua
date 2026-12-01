-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Paste over a visual selection without replacing the clipboard
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without replacing clipboard" })

-- Split navigation: move between Vim splits and, in Rex (REX_BLOCK set), hand off
-- at the edge of Vim so focus moves to the neighbouring Rex pane.
-- Rex's init.lua passes ctrl+h/j/k/l through to Vim while Vim is focused.
local in_rex = vim.env.REX_BLOCK ~= nil
local rex_bin = (vim.env.REX_BIN_DIR and vim.env.REX_BIN_DIR .. "/rex") or "rex"

local function navigate(wincmd, rex_direction)
	local win = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. wincmd)
	if in_rex and vim.api.nvim_get_current_win() == win then
		vim.system({ rex_bin, "focus", rex_direction }, { text = true }, function(result)
			if result.code ~= 0 then
				vim.schedule(function()
					vim.notify(
						"rex focus " .. rex_direction .. " failed: " .. (result.stderr or ""),
						vim.log.levels.WARN
					)
				end)
			end
		end)
	end
end

vim.keymap.set("n", "<C-h>", function()
	navigate("h", "left")
end, { desc = "Go to left split or pane" })
vim.keymap.set("n", "<C-j>", function()
	navigate("j", "down")
end, { desc = "Go to lower split or pane" })
vim.keymap.set("n", "<C-k>", function()
	navigate("k", "up")
end, { desc = "Go to upper split or pane" })
vim.keymap.set("n", "<C-l>", function()
	navigate("l", "right")
end, { desc = "Go to right split or pane" })
