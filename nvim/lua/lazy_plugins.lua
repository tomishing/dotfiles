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
					hint = "",
					info = "",
					warning = "",
					error = "",
				},
			},
			filters = { dotfiles = false },
		},
		config = function(_, opts)
			require("nvim-tree").setup(opts)
			-- On Neovim 0.13+ nvim-tree restores itself on SessionLoadPost, which closes the
			-- tree possession has just reopened. Let possession handle it alone.
			for _, event in ipairs({ "SessionWritePre", "SessionLoadPost" }) do
				pcall(vim.api.nvim_clear_autocmds, { group = "NvimTree", event = event })
			end
		end,
	},
	{
		-- `main` branch (rewrite for Neovim 0.11+). The old `master` branch broke
		-- highlighting in .qmd files with code chunks on Neovim 0.13 (2026-12-17).
		-- main does not support lazy-loading; highlighting is started below.
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").setup()
			-- async; a no-op for parsers that are already installed
			require("nvim-treesitter").install({
				"r",
				"json",
				"python",
				"lua",
				"html",
				"css",
				"yaml",
				"vim",
				"vimdoc",
				"query",
				"regex",
				"bash",
				"markdown",
				"markdown_inline",
				"javascript",
				"latex",
			})
			-- quarto/rmd use the markdown parser (quarto-nvim also registers this)
			vim.treesitter.language.register("markdown", { "quarto", "rmd" })
			-- Same as the old `highlight = { enable = true }`: start treesitter for
			-- every filetype that has a parser; silently skip the rest.
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("user_treesitter_start", { clear = true }),
				callback = function(args)
					pcall(vim.treesitter.start, args.buf)
				end,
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
		cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog", "LspInfo", "LspLog", "LspStart", "LspStop", "LspRestart" },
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
			autosave = { current = true },
			hooks = {
				-- nvim-tree keeps its old root once opened; point it at the loaded session.
				-- (sync_root_with_cwd would also move it on every file change, due to autochdir.)
				after_load = function()
					local core = package.loaded["nvim-tree.core"]
					if core and core.get_explorer() then
						require("nvim-tree.api").tree.change_root(vim.fn.getcwd())
					end
				end,
			},
			commands = {
				save = "PSave",
				load = "PLoad",
				delete = "PDelete",
				list = "PList",
				close = "PClose",
			},
			plugins = {
				delete_hidden_buffers = {
					-- default is { "before_load", "before_save" }; possession merges lists by
					-- index, so slot 2 must be set to false explicitly. Saving should not
					-- delete buffers (it aborts :PSave when a hidden buffer is modified).
					hooks = { "before_load", false },
					force = function(buf)
						return _G.possession_disposable_buf(buf)
					end,
				},
			},
		},
		config = function(_, opts)
			-- Buffers that are safe to force-delete: terminals (e.g. a running
			-- `quarto preview`) and otter.nvim's hidden helper buffers (*.otter.*),
			-- which are unlisted and always "modified". Real files are never forced.
			-- Also unnamed buffers with at most 3 characters: a stray key typed into the
			-- empty startup buffer would otherwise block every session switch.
			_G.possession_disposable_buf = function(buf)
				local name = vim.api.nvim_buf_get_name(buf)
				if name == "" and vim.bo[buf].buftype == "" then
					local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
					return #lines <= 1 and vim.fn.strchars(vim.trim(lines[1] or "")) <= 3
				end
				return vim.bo[buf].buftype == "terminal" or name:match("%.otter%.[^/]+$") ~= nil
			end
			require("possession").setup(opts)
			-- :PClose deletes buffers without force, which fails (E89) on the buffers
			-- above. Remove them first; other buffers are still protected.
			local session = require("possession.session")
			local close = session.close
			session.close = function(force)
				for _, buf in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_valid(buf) and _G.possession_disposable_buf(buf) then
						pcall(vim.api.nvim_buf_delete, buf, { force = true })
					end
				end
				return close(force)
			end
		end,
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
