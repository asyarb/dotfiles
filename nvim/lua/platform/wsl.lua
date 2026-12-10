-- WSL: use the Windows clipboard through win32yank.
local M = {}

function M.setup()
	vim.g.clipboard = {
		name = "win32yank-wsl",
		copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
		paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
		cache_enabled = true,
	}
end

return M
