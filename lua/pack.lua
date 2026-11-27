-- Plugin management (Neovim 0.12 built-in vim.pack)
--
-- Plugins are installed to site/pack/core/opt/ by default.
-- Missing plugins from the lockfile are offered at startup and installed only
-- after confirmation. Run :PackInstall to retry or install newly configured plugins.
-- Restart Neovim after :PackInstall to load plugins with their configuration.
-- Update with: vim.pack.update() → review → :write to confirm

local M = {}

local SRC = {
	["nvim-treesitter"] = "https://github.com/neovim-treesitter/nvim-treesitter",
	["treesitter-parser-registry"] = "https://github.com/neovim-treesitter/treesitter-parser-registry",

	["gitsigns.nvim"] = "https://github.com/lewis6991/gitsigns.nvim",
	["nvim-surround"] = "https://github.com/kylechui/nvim-surround",
	["conform.nvim"] = "https://github.com/stevearc/conform.nvim",
	["SchemaStore.nvim"] = "https://github.com/b0o/SchemaStore.nvim",
	["diagflow.nvim"] = "https://github.com/dgagn/diagflow.nvim",
	["mini.pick"] = "https://github.com/nvim-mini/mini.pick",
	["which-key.nvim"] = "https://github.com/folke/which-key.nvim",
	["nvim-tree.lua"] = "https://github.com/nvim-tree/nvim-tree.lua",
	["nvim-web-devicons"] = "https://github.com/nvim-tree/nvim-web-devicons",
	["blink.cmp"] = "https://github.com/Saghen/blink.cmp",
	["nvim-autopairs"] = "https://github.com/windwp/nvim-autopairs",
	["edge"] = "https://github.com/sainnhe/edge",
	["toggleterm.nvim"] = "https://github.com/akinsho/toggleterm.nvim",
}

local VERSION = {
	["nvim-surround"] = vim.version.range("4.*"),
	["blink.cmp"] = vim.version.range("1.*"),
}

local function spec(name)
	local src = SRC[name]
	if not src then
		error("pack.ensure: unknown plugin " .. tostring(name))
	end
	return { src = src, name = name, version = VERSION[name] }
end

-- Reconcile the lockfile once. An empty spec list avoids registering plugins
-- before their individual configs load; missing plugins still require consent.
vim.pack.add({}, { confirm = true, load = false })

--- Load an installed plugin. Returns false when installation was declined.
function M.ensure(name)
	local plugin_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "core", "opt", name)
	if vim.fn.isdirectory(plugin_dir) == 0 then
		return false
	end
	vim.pack.add({ spec(name) }, { confirm = true })
	return true
end

vim.api.nvim_create_user_command("PackInstall", function()
	local specs = {}
	for name in pairs(SRC) do
		table.insert(specs, spec(name))
	end
	-- Plugin configs may have returned early; loading scripts alone cannot replay them.
	vim.pack.add(specs, { confirm = true, load = false })
	vim.notify("Restart Neovim to configure any newly installed plugins.", vim.log.levels.INFO)
end, { desc = "Install configured Neovim plugins (restart to apply)" })

return M
