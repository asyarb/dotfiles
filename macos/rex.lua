-- Rex config migrated from tmux (~/.tmux.conf), Ghostty and iTerm2.

-- tmux (~/.tmux.conf), prefix ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })                -- :40
rex.bind("ctrl+a>h", "pane.resize", { amount = 5, direction = "left" })       -- :74
rex.bind("ctrl+a>j", "pane.resize", { amount = 5, direction = "down" })       -- :75
rex.bind("ctrl+a>k", "pane.resize", { amount = 5, direction = "up" })         -- :76
rex.bind("ctrl+a>l", "pane.resize", { amount = 5, direction = "right" })      -- :77
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })                   -- :80
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })                    -- :81
rex.bind("ctrl+a>c", "client.tab.new")                                        -- :82

-- vim-tmux-navigator (~/.tmux.conf:10) default pane focus keys.
-- Like the plugin's is_vim check: when the focused pane runs Vim (or fzf),
-- the key goes to it; otherwise Rex moves focus to the neighbouring pane.
local vim_names = {
  vi = true, vim = true, nvim = true, view = true, gvim = true, lvim = true,
  vimx = true, vimdiff = true, nvimdiff = true, gvimdiff = true, fzf = true,
}

local function pane_runs_vim(ctx)
  local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
  local fg = p and p.foreground
  if not fg then return false end
  local name = (fg.name or fg.argv0 or ""):match("[^/]*$"):lower()
  return vim_names[name] == true
end

-- A key handler can't queue client actions (pane.focus), so move focus on the
-- server: the session API first, then the rex CLI the server itself runs from.
local rex_cli = os.getenv("HOME")
  .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local rex_socket = "unix://" .. os.getenv("HOME"):gsub(" ", "%%20") .. "/Library/Application%20Support/rex/server.sock"

local function focus_direction(ctx, direction)
  local ok, r = pcall(rex.session.focus_direction, { session_id = ctx.session_id, direction = direction })
  if ok and r then return end
  local args = { rex_cli, "-S", rex_socket, "focus", direction }
  if ctx.session_id then
    table.insert(args, "-s")
    table.insert(args, ctx.session_id)
  end
  rex.exec(args, { timeout = 5 })
end

for key, direction in pairs({ ["ctrl+h"] = "left", ["ctrl+j"] = "down", ["ctrl+k"] = "up", ["ctrl+l"] = "right" }) do
  rex.bind(key, function(ctx)
    if pane_runs_vim(ctx) then return false end -- let Vim have the key
    focus_direction(ctx, direction)
    return true
  end)
end

-- tmux bind -r: repeat mode (ctrl+a r enters, enter/escape leaves)
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })       -- :74
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })       -- :75
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })         -- :76
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })      -- :77

-- iTerm2 (Default profile Keyboard Map, single-key hex codes)
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+shift+2" })   -- 0x32-0x40000 -> 0x00
rex.bind("ctrl+3", "pane.send_key", { key = "esc" })            -- 0x33-0x40000 -> 0x1b
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" })        -- 0x34-0x40000 -> 0x1c
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" })         -- 0x35-0x40000 -> 0x1d
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" })   -- 0x36-0x40000 -> 0x1e
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" })   -- 0x37-0x40000 -> 0x1f
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" })      -- 0x38-0x40000 -> 0x7f
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })   -- 0x2d-0x40000 -> 0x1f
