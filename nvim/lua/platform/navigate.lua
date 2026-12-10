-- ctrl+h/j/k/l moves between Vim splits and, at the edge of Vim, hands off to
-- the terminal so focus moves to its neighbouring pane (like vim-tmux-navigator).
local M = {}

---@param focus fun(direction: "left"|"down"|"up"|"right") moves terminal focus
function M.setup(focus)
	local keys = { h = "left", j = "down", k = "up", l = "right" }
	for key, direction in pairs(keys) do
		vim.keymap.set("n", "<C-" .. key .. ">", function()
			local win = vim.api.nvim_get_current_win()
			vim.cmd("wincmd " .. key)
			if vim.api.nvim_get_current_win() == win then
				focus(direction)
			end
		end, { desc = "Go to " .. direction .. " split or pane" })
	end
end

---Run a command in the background, warning if it fails.
---@param cmd string[]
function M.run(cmd)
	vim.system(cmd, { text = true }, function(result)
		if result.code ~= 0 then
			vim.schedule(function()
				vim.notify(table.concat(cmd, " ") .. " failed: " .. (result.stderr or ""), vim.log.levels.WARN)
			end)
		end
	end)
end

return M
