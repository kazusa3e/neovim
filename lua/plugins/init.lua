-- Plugin toggles. Set to `false` to skip installing/loading a plugin.
local plugins = {
	treesitter = true, -- nvim-treesitter (+ parser registry): highlight/indent/parsers
	completion = true, -- blink.cmp: LSP/path/snippet/buffer completion
	lsp = true, -- native LSP config (no external plugin)
	diagflow = true, -- diagflow.nvim: display diagnostics for the current line
	gitsigns = true, -- gitsigns.nvim: preview, stage, reset, and navigate Git hunks
	surround = true, -- nvim-surround: add/delete/change via `s`/`ds`/`cs` (VS Code-style `s`)
	conform = true, -- conform.nvim: external formatters with LSP fallback
	pick = true, -- mini.pick: fuzzy finder (files/buffers/grep/symbols)
	whichkey = true, -- which-key.nvim: keybinding hints
	explorer = true, -- nvim-tree.lua: file tree sidebar
	autopairs = true, -- nvim-autopairs: insert and manage matching delimiters
	edge = true, -- edge: colorscheme
	terminal = true, -- toggleterm.nvim: persistent floating shell and LazyGit
}

if plugins.edge then
	require("plugins.edge")
end

if plugins.treesitter then
	require("treesitter")
end

-- Load completion before LSP so blink.cmp can extend client capabilities.
if plugins.completion then
	require("plugins.blink")
end

if plugins.autopairs then
	require("plugins.autopairs")
end

if plugins.lsp then
	require("lsp")
end

-- Load after LSP so Diagflow can replace native virtual text.
if plugins.diagflow then
	require("plugins.diagflow")
end

if plugins.gitsigns then
	require("plugins.gitsigns")
end

if plugins.surround then
	require("plugins.surround")
end

if plugins.conform then
	require("plugins.conform")
end

if plugins.pick then
	require("plugins.pick")
end

if plugins.explorer then
	require("plugins.nvim-tree")
end

if plugins.terminal then
	require("plugins.toggle-terminal")
end

if plugins.whichkey then
	require("plugins.which-key")
end
