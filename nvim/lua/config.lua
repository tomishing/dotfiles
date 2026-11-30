-- publicly shared in github
local g = vim.g
local cmd = vim.cmd
local fn = vim.fn
local bo = vim.bo

-- folding
g.markdown_folding = 1

--serch engine
--setting for search over dictionary.com
-- \saw is going to look for a word under the cursor
g.browser_search_engines = {
	dictcom = "https://www.dictionary.com/browse/%s",
	cambridge_j = "https://dictionary.cambridge.org/us/dictionary/english-japanese/%s",
	cambridge = "https://dictionary.cambridge.org/us/dictionary/english/%s",
}
g.browser_search_default_engine = "cambridge"

-- leap.nvim
--s with two words: search forward
--S with two words: search backward
--use cl instead of s
--use cc instead of S
require("leap").add_default_mappings()

-- fzf_session setting
g.fzf_session_path = "/home/tomishing/.config/nvim/session"


--- lualineO
-- theme: eg. papercolor_dark

local function is_markdown()
	return bo.filetype == "markdown"
end
local function word_count()
	return fn.wordcount().words .. " words"
end

require("lualine").setup({
	options = {
		theme = "auto",
		-- globalstatus = true,
	},
	sections = {
		-- markdown: word count, encoding, filetype
		-- others:   encoding, filetype, fileformat
		lualine_x = {
			{ word_count, cond = is_markdown },
			"encoding",
			"filetype",
			{
				"fileformat",
				cond = function()
					return not is_markdown()
				end,
			},
		},
	},
})

--- gitsigns

require("gitsigns").setup()

--- plenary settings
--local async = require('plenary.async')

--- treesitter

require("nvim-treesitter.configs").setup({
	ensure_installed = {
		"r",
		"json",
		"python",
		"lua",
		"html",
		"css",
		"yaml",
		"vim",
		"regex",
		"bash",
		"markdown",
		"markdown_inline",
		"javascript",
	},
	--    ignore_install = { "markdown"},
	--    auto_install = true,
	highlight = { enable = true },
})

--- scrollbar settings for scrollbar and hlslens
require("hlslens").setup()
require("scrollbar").setup()

--require('scrollbar.handlers.search').setup()

--- nvim-tree
require("nvim-tree").setup({
	diagnostics = {
		enable = true,
		show_on_dirs = false,
		show_on_open_dirs = true,
		debounce_delay = 50,
		severity = {
			min = vim.diagnostic.severity.HINT,
			max = vim.diagnostic.severity.ERROR,
		},
		icons = {
			hint = "",
			info = "",
			warning = "",
			error = "",
		},
	},
	filters = {
		dotfiles = false,
	},
})

-- lsp-server settings: mason, and mason-lspconfig
-- So far, lint is working well without this packages, these are ommited.
require("mason").setup({
	ui = {
		icons = {
			package_installed = "✓",
			package_pending = "➜",
			package_uninstalled = "✗",
		},
	},
})
-- LSP (Neovim 0.11+ API). nvim-lspconfig only supplies the server definitions.
-- Shared settings for every server:
vim.lsp.config("*", {
	capabilities = require("cmp_nvim_lsp").default_capabilities(),
})
-- mason-lspconfig v2 automatically enables every server installed with Mason.
require("mason-lspconfig").setup()
-- Also enable servers that may be installed outside Mason (calling enable twice is harmless).
vim.lsp.enable({ "r_language_server", "pyright", "lua_ls", "sqlls", "vimls", "html", "marksman", "yamlls" })

-- LSP handlers
--vim.lsp.handlers["textDocument/publishDiagnostics"] = vim.lsp.with(
--  vim.lsp.diagnostic.on_publish_diagnostics, { virtual_text = false }
--)

-- diagnostic settings
vim.diagnostic.config({
	virtual_text = true,
	signs = true,
	underline = false,
	update_in_insert = true,
})

-- noice
require("noice").setup({
	lsp = {
		-- override markdown rendering so that **cmp** and other plugins use **Treesitter**
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = true,
			["vim.lsp.util.stylize_markdown"] = true,
			["cmp.entry.get_documentation"] = true,
		},
	},
	-- you can enable a preset for easier configuration
	presets = {
		bottom_search = true, -- use a classic bottom cmdline for search
		command_palette = true, -- position the cmdline and popupmenu together
		long_message_to_split = true, -- long messages will be sent to a split
		inc_rename = false, -- enables an input dialog for inc-rename.nvim
		lsp_doc_border = false, -- add a border to hover docs and signature help
	},
	-- require('quarto').setup(),
})

-- require('live-preview').setup()
require("telescope").load_extension("possession")
-- outline: toc, table of contents

require("outline").setup({
	outline_window = {
		width = 30,
	},
})
-- conform
require("conform").setup({
	formatters_by_ft = {
		javascript = { "biome" },
		javascriptreact = { "biome" },
		typescript = { "biome" },
		typescriptreact = { "biome" },
		json = { "biome" },
		-- Markdown / HTML / YAML
		markdown = { "prettierd" },
		html = { "prettierd" },
		yaml = { "prettierd" },
		-- Lua
		lua = { "stylua" },
		-- Python
		python = { "ruff" },
		-- SQL
		sql = { "sqlfluff", "sqlfmt", stop_after_first = true },
	},
	format_on_save = {
		timeout_ms = 1000,
		lsp_format = "never", -- IMPORTANT: prevent LSP formatting conflicts
	},
})
