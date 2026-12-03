return {
	{ -- colorschemes
		"EdenEast/nightfox.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("nightfox").setup({
				groups = {
					all = {
						WinSeparator = { fg = "palette.comment", bg = "NONE" },
					},
				},
			})
			vim.cmd.colorscheme("nordfox")
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			-- markdown: word count, encoding, filetype
			-- others:   encoding, filetype, fileformat
			local function is_markdown()
				return vim.bo.filetype == "markdown"
			end
			local function word_count()
				return vim.fn.wordcount().words .. " words"
			end
			require("lualine").setup({
				options = { theme = "auto" },
				sections = {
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
		end,
	},
	{
		"nvim-tree/nvim-tree.lua",
		cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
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
					hint = "",
					info = "",
					warning = "",
					error = "",
				},
			},
			filters = { dotfiles = false },
		},
	},
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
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
				highlight = { enable = true },
			})
		end,
	},
	{ -- fzf
		"junegunn/fzf",
		event = "VeryLazy",
		dependencies = { "junegunn/fzf.vim" },
	},
	{ "rhysd/vim-grammarous", ft = "markdown" },
	{ "preservim/vim-wordy", ft = "markdown" },
	{ "jeffkreeftmeijer/vim-numbertoggle", event = { "BufReadPre", "BufNewFile" } },
	{ "lewis6991/gitsigns.nvim", event = { "BufReadPre", "BufNewFile" }, opts = {} },
	{ -- leap: s / S with two chars to jump forward / backward
		url = "https://codeberg.org/andyg/leap.nvim",
		event = "VeryLazy",
		dependencies = { "tpope/vim-repeat" },
		config = function()
			require("leap").add_default_mappings()
		end,
	},
	{
		"kylechui/nvim-surround",
		version = "*",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	},
	{ "psliwka/vim-smoothie" },
	{ -- lsp
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
		},
		config = function()
			require("mason").setup({
				ui = {
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})
			-- Neovim 0.11+ API. nvim-lspconfig only supplies the server definitions.
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})
			-- mason-lspconfig v2 automatically enables every server installed with Mason.
			require("mason-lspconfig").setup()
			-- Also enable servers that may be installed outside Mason (calling enable twice is harmless).
			vim.lsp.enable({ "r_language_server", "pyright", "lua_ls", "sqlls", "vimls", "html", "marksman", "yamlls" })
		end,
	},
	{
		"petertriho/nvim-scrollbar",
		config = function()
			require("scrollbar").setup()
		end,
	},
	{ "kevinhwang91/nvim-hlslens", lazy = true, opts = {} }, -- loaded by the n/N/* maps in keymap.lua
	{ "lambdalisue/readablefold.vim", event = { "BufReadPre", "BufNewFile" } },
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		opts = {
			start_in_insert = true,
			persist_mode = false,
		},
	},
	{
		"shellRaining/hlchunk.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			chunk = { enable = true },
			indent = { enable = true },
		},
	},
	{
		"hrsh7th/nvim-cmp",
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"hrsh7th/cmp-cmdline",
			"hrsh7th/cmp-emoji",
			"f3fora/cmp-spell",
			"octaltree/cmp-look",
			{ "saadparwaiz1/cmp_luasnip", dependencies = { "L3MON4D3/LuaSnip" } },
			"onsails/lspkind-nvim",
			"hrsh7th/cmp-nvim-lua",
			"aspeddro/cmp-pandoc.nvim",
		},
		config = function()
			require("completion")
		end,
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			spec = {
				{ "<leader>tt", desc = "Markdown Table" },
			},
		},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (which-key)",
			},
		},
	},
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			"MunifTanjim/nui.nvim",
			{
				"rcarriga/nvim-notify",
				opts = { timeout = 3000 },
			},
		},
		opts = {
			lsp = {
				-- override markdown rendering so that **cmp** and other plugins use **Treesitter**
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
					["cmp.entry.get_documentation"] = true,
				},
			},
			presets = {
				bottom_search = true, -- use a classic bottom cmdline for search
				command_palette = true, -- position the cmdline and popupmenu together
				long_message_to_split = true, -- long messages will be sent to a split
				inc_rename = false, -- enables an input dialog for inc-rename.nvim
				lsp_doc_border = false, -- add a border to hover docs and signature help
			},
		},
	},
	{ "dhruvasagar/vim-table-mode", ft = "markdown" },
	{ "RRethy/vim-illuminate", event = { "BufReadPre", "BufNewFile" } },
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = "markdown",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		opts = {},
	},
	{ "windwp/nvim-ts-autotag", event = { "BufReadPre", "BufNewFile" }, opts = {} },
	{
		"echasnovski/mini.nvim",
		version = "*",
		config = function()
			require("mini.pairs").setup() -- auto-close brackets and quotes
		end,
	},
	{
		"norcalli/nvim-colorizer.lua",
		config = function()
			require("colorizer").setup({
				"*",
				css = { rgb_fn = true },
				html = { names = false },
			})
		end,
	},
	{
		"nvim-telescope/telescope.nvim",
		tag = "0.1.8",
		cmd = "Telescope",
		dependencies = { "nvim-lua/plenary.nvim" },
		keys = {
			{ "<leader>ft", "<cmd>Telescope find_files<CR>", desc = "Telescope find files" },
			{ "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Telescope live grep" },
			{ "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Telescope buffers" },
			{ "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Telescope help tags" },
			{ "<leader>dp", "<cmd>Telescope possession list<CR>", desc = "Telescope possession list" },
		},
		config = function()
			require("telescope").load_extension("possession")
		end,
	},
	{
		"jedrzejboczar/possession.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			session_dir = "/home/tomishing/Dropbox/neovim/possession",
			commands = {
				save = "PSave",
				load = "PLoad",
				delete = "PDelete",
				list = "PList",
				close = "PClose",
			},
		},
	},
	{
		"hedyhli/outline.nvim",
		cmd = { "Outline", "OutlineOpen" },
		keys = {
			{ "<leader>o", "<cmd>Outline<CR>", desc = "Toggle outline" },
		},
		opts = {
			outline_window = { width = 30 },
		},
	},
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		cmd = "ConformInfo",
		opts = {
			formatters_by_ft = {
				javascript = { "biome" },
				javascriptreact = { "biome" },
				typescript = { "biome" },
				typescriptreact = { "biome" },
				json = { "biome" },
				markdown = { "prettierd" },
				html = { "prettierd" },
				yaml = { "prettierd" },
				lua = { "stylua" },
				python = { "ruff" },
				sql = { "sqlfluff", "sqlfmt", stop_after_first = true },
			},
			format_on_save = {
				timeout_ms = 1000,
				lsp_format = "never", -- prevent LSP formatting conflicts
			},
		},
	},
	{
		"quarto-dev/quarto-nvim",
		dependencies = {
			"jmbuhr/otter.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		config = function()
			require("quarto").setup({
				lspFeatures = {
					enabled = true,
					chunks = "all",
					languages = { "r", "python", "julia", "bash", "html" },
					diagnostics = {
						enabled = true,
						triggers = { "BufWritePost" },
					},
					completion = {
						enabled = true,
					},
				},
				codeRunner = {
					enabled = true,
					default_method = "slime", -- or "molten", "toggleterm", "iron"
				},
			})
		end,
	},
}
