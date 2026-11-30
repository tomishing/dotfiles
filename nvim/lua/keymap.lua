--keymaps

local opts = { silent = true }
local map = vim.keymap.set

--jk <ESC>
map("i", "jk", "<esc>", opts)
map("i", "ｊｋ", "<esc>")
map("n", "い", "i")
map("i", "：ｗ", ":w")

-- nvim-tree
map("n", "<C-n>", "<cmd>NvimTreeToggle<CR>", opts)
map("n", "<leader>n", "<cmd>NvimTreeFindFile<CR>", opts)

-- fzf
map("n", "<leader>bz", "<cmd>Buffers<CR>", { silent = true, desc = "Fuzzy search buffers" })
map("n", "<leader>fz", "<cmd>Files<CR>", { silent = true, desc = "Fuzzy search files" })

-- telescope and possession maps are in the telescope spec (lazy_plugins.lua)

-- switch to another terminal or panes
map("t", "<esc>", [[<C-\><C-n>]])
for _, dir in ipairs({ "h", "j", "k", "l" }) do
	map({ "t", "i" }, "<A-" .. dir .. ">", [[<C-\><C-n><C-w>]] .. dir)
	map("n", "<A-" .. dir .. ">", "<C-w>" .. dir)
end

-- tabpage: switch to another tab page
map({ "n", "v" }, "<leader>ta", "<cmd>tabnew<CR>", opts)
map({ "n", "v" }, "<leader>tc", "<cmd>tabclose<CR>", opts)
map({ "n", "v" }, "]t", "<cmd>tabnext<CR>", opts)
map({ "n", "v" }, "[t", "<cmd>tabprevious<CR>", opts)

-- toggleterm settings and R
map("n", "<leader>tv", "<cmd>ToggleTerm size=70 direction=vertical<CR>", { desc = "Toggle vertical terminal" })
map("n", "<leader>td", "<cmd>ToggleTerm size=20 direction=horizontal<CR>", { desc = "Toggle horizontal terminal" })
map("n", "<leader>2td", "<cmd>2ToggleTerm size=15 direction=horizontal<CR>")
map("n", "<leader>tf", "<cmd>ToggleTerm direction=float<CR>")
map("n", "<leader>rr", '<cmd>TermExec size=75 direction=vertical cmd="R"<CR>', { desc = "Toggle R vertically" })
map("n", "<leader>rd", '<cmd>TermExec size=30 direction=horizontal cmd="R"<CR>', { desc = "Toggle R horizontally" })
map("n", "<leader>ff", "<cmd>ToggleTermSendCurrentLine<CR>", { silent = true, desc = "Send current line in R" })
map("v", "<leader>fa", ":ToggleTermSendVisualLines<CR>", { silent = true, desc = "Send visual lines in R" })
map("n", "<leader>2ff", "<cmd>ToggleTermSendCurrentLine 2<CR>", opts)
map("v", "<leader>2fa", ":ToggleTermSendVisualLines 2<CR>", opts)

-- hlslens
map("n", "n", [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR><Cmd>lua require('hlslens').start()<CR>]], opts)
map("n", "N", [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR><Cmd>lua require('hlslens').start()<CR>]], opts)
map("n", "*", [[*<Cmd>lua require('hlslens').start()<CR>]], opts)
map("n", "#", [[#<Cmd>lua require('hlslens').start()<CR>]], opts)
map("n", "g*", [[g*<Cmd>lua require('hlslens').start()<CR>]], opts)
map("n", "g#", [[g#<Cmd>lua require('hlslens').start()<CR>]], opts)

-- highlight
map("n", "<Leader>l", "<cmd>noh<CR>", opts)

-- lsp (K for hover is a Neovim 0.11 default)
local lbuf = vim.lsp.buf
local dia = vim.diagnostic

local function diagnostic_goto(next, severity)
	local count = next and 1 or -1
	severity = severity and dia.severity[severity] or nil
	return function()
		dia.jump({ count = count, severity = severity, float = true })
	end
end

-- format with conform (same formatters as format-on-save); LSP only when conform has none
map({ "n", "v" }, "gf", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { silent = true, desc = "Format (conform)" })
map("n", "gr", lbuf.references, opts)
map("n", "gd", lbuf.definition, opts)
map("n", "gD", lbuf.declaration, opts)
map("n", "gi", lbuf.implementation, opts)
map("n", "gn", lbuf.rename, opts)
map("n", "ga", lbuf.code_action, opts)
map("n", "ge", dia.open_float, opts)
map("n", "]d", diagnostic_goto(true), { silent = true, desc = "Next diagnostic" })
map("n", "[d", diagnostic_goto(false), { silent = true, desc = "Prev diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { silent = true, desc = "Next error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { silent = true, desc = "Prev error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { silent = true, desc = "Next warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { silent = true, desc = "Prev warning" })
map("n", "]i", diagnostic_goto(true, "INFO"), { silent = true, desc = "Next info" })
map("n", "[i", diagnostic_goto(false, "INFO"), { silent = true, desc = "Prev info" })
map("n", "]h", diagnostic_goto(true, "HINT"), { silent = true, desc = "Next hint" })
map("n", "[h", diagnostic_goto(false, "HINT"), { silent = true, desc = "Prev hint" })
