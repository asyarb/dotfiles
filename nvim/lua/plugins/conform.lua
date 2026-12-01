---@type conform.FiletypeFormatterInternal
local js = { "vp_fmt", "prettier", "oxfmt", stop_after_first = true }

-- Cache of directory -> whether a package.json at or above it depends on vite-plus.
local vite_plus_cache = {}

---@param dir string
---@return boolean
local function uses_vite_plus(dir)
	if vite_plus_cache[dir] == nil then
		local found = vim.fs.find(function(name, path)
			if name ~= "package.json" then
				return false
			end
			local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(path, name))
			return ok and table.concat(lines, "\n"):find('"vite%-plus"') ~= nil
		end, { path = dir, upward = true, limit = 1 })
		vite_plus_cache[dir] = #found > 0
	end
	return vite_plus_cache[dir]
end

return {
	"stevearc/conform.nvim",

	---@module 'conform'
	---@type conform.setupOpts
	opts = {
		formatters = {
			-- Vite+ projects: format through `vp fmt`, which runs oxfmt with the
			-- formatter config from the Vite config.
			vp_fmt = {
				meta = {
					url = "https://viteplus.dev/guide/fmt",
					description = "Vite+ formatter (oxfmt).",
				},
				command = require("conform.util").from_node_modules("vp"),
				args = { "fmt", "--stdin-filepath", "$FILENAME" },
				stdin = true,
				-- vp must run inside a workspace package.
				cwd = require("conform.util").root_file({ "package.json" }),
				require_cwd = true,
				condition = function(_, ctx)
					return uses_vite_plus(ctx.dirname)
				end,
			},
		},
		formatters_by_ft = {
			lua = { "stylua" },
			fish = { "fish_indent" },
			sh = { "shfmt" },
			php = { "pint" },
			go = { "gofmt" },

			css = js,
			typescriptreact = js,
			typescript = js,
			html = js,
			javascript = js,
			json = js,
			markdown = js,
			astro = { "prettier" },
		},
	},
}
