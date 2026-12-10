-- Rex terminal (macOS): move focus to the neighbouring Rex pane. Rex's
-- init.lua (macos/rex.lua) passes ctrl+h/j/k/l through to Vim while Vim is focused.
local M = {}

local rex_bin = (vim.env.REX_BIN_DIR and vim.env.REX_BIN_DIR .. "/rex") or "rex"

function M.focus(direction)
	require("platform.navigate").run({ rex_bin, "focus", direction })
end

return M
