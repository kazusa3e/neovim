local pick = require("mini.pick")
local api = vim.api
local ns = api.nvim_create_namespace("MiniPickDocumentSymbols")
local method = "textDocument/documentSymbol"

local styles = {
	File = { "󰈙", "Directory" },
	Module = { "󰏗", "Include" },
	Namespace = { "󰅩", "Include" },
	Package = { "󰏖", "Include" },
	Class = { "󰠱", "Type" },
	Method = { "󰆧", "Function" },
	Property = { "󰜢", "Identifier" },
	Field = { "󰜢", "Identifier" },
	Constructor = { "󰒓", "Function" },
	Enum = { "󰒻", "Type" },
	Interface = { "", "Type" },
	Function = { "󰊕", "Function" },
	Variable = { "󰀫", "Identifier" },
	Constant = { "󰏿", "Constant" },
	String = { "󰉿", "String" },
	Number = { "󰎠", "Number" },
	Boolean = { "󰔡", "Boolean" },
	Array = { "󰅪", "Type" },
	Object = { "󰅩", "Type" },
	Key = { "󰌋", "Identifier" },
	Null = { "󰟢", "Constant" },
	EnumMember = { "󰒻", "Constant" },
	Struct = { "󰙅", "Type" },
	Event = { "", "Special" },
	Operator = { "󰆕", "Operator" },
	TypeParameter = { "󰊄", "Type" },
	Unknown = { "󰘦", "Normal" },
}

local function single_line(text)
	return (text:gsub("[%z\r\n\t]", " "))
end

local function symbol_items(symbols, buf, uri, encoding)
	local items = {}
	local function collect(nodes, depth, ancestors)
		for _, symbol in ipairs(nodes) do
			local name = single_line(symbol.name)
			local children = symbol.children or {}
			local location = symbol.location
			local range = symbol.selectionRange or symbol.range or (location and location.range)
			if range and (not location or location.uri == uri) then
				local pos = range.start
				local line = api.nvim_buf_get_lines(buf, pos.line, pos.line + 1, false)[1] or ""
				local kind = vim.lsp.protocol.SymbolKind[symbol.kind]
				local style = styles[kind] or styles.Unknown
				local breadcrumb = ancestors
				if location and type(symbol.containerName) == "string" and symbol.containerName ~= "" then
					breadcrumb = single_line(symbol.containerName) .. " > "
				end
				items[#items + 1] = {
					text = name,
					bufnr = buf,
					lnum = pos.line + 1,
					col = vim.str_byteindex(line, encoding, pos.character, false) + 1,
					depth = depth,
					breadcrumb = breadcrumb,
					is_parent = #children > 0,
					icon = style[1],
					hl = style[2],
				}
			end
			collect(children, depth + 1, ancestors .. name .. " > ")
		end
	end
	collect(symbols, 0, "")
	return items
end

local function show(buf, items, query)
	-- Keep the actual text as the symbol name so MiniPick highlights matches on it.
	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	pick.default_show(buf, items, query)
	local filtered = #query > 0
	for i, item in ipairs(items) do
		local indent = filtered and "" or string.rep("  ", item.depth)
		local prefix = { { indent .. item.icon .. " ", item.hl } }
		if filtered and item.breadcrumb ~= "" then
			prefix[#prefix + 1] = { item.breadcrumb, "Comment" }
		end
		api.nvim_buf_set_extmark(buf, ns, i - 1, 0, {
			virt_text = prefix,
			virt_text_pos = "inline",
			hl_mode = "combine",
			hl_group = not filtered and item.is_parent and "Comment" or item.hl,
			end_col = #item.text,
			priority = vim.hl.priorities.syntax,
		})
	end
end

local function document_symbols()
	local buf = api.nvim_get_current_buf()
	local win = api.nvim_get_current_win()
	local client = vim.lsp.get_clients({ bufnr = buf, method = method })[1]
	if not client then
		vim.notify("No language server providing document symbols", vim.log.levels.INFO)
		return
	end

	local params = { textDocument = vim.lsp.util.make_text_document_params(buf) }
	local sent = client:request(method, params, function(err, result)
		if api.nvim_get_current_win() ~= win or api.nvim_get_current_buf() ~= buf or pick.is_picker_active() then
			return
		end
		if err then
			vim.notify("Document symbols: " .. err.message, vim.log.levels.WARN)
			return
		end
		local symbols = type(result) == "table" and result or {}
		local items = symbol_items(symbols, buf, params.textDocument.uri, client.offset_encoding)
		if #items == 0 then
			vim.notify("No document symbols", vim.log.levels.INFO)
			return
		end
		pick.start({ source = { name = "Document symbols", items = items, show = show } })
	end, buf)
	if not sent then
		vim.notify("Could not request document symbols", vim.log.levels.WARN)
	end
end

vim.keymap.set("n", "go", document_symbols, { desc = "LSP: document symbols" })
