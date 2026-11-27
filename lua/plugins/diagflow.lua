if not require("pack").ensure("diagflow.nvim") then
	return
end

require("diagflow").setup({
	gap_size = 1,
	scope = "line",
	severity_colors = {
		error = "DiagnosticError",
		warn = "DiagnosticWarn",
		info = "DiagnosticInfo",
		hint = "DiagnosticHint",
	},
})
