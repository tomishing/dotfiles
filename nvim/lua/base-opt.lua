local g = vim.g
local o = vim.opt

-- Disable some builtin vim plugins
local disabled_built_ins = {
	"2html_plugin",
	"getscript",
	"getscriptPlugin",
	"gzip",
	"logipat",
	"netrw",
	"netrwPlugin",
	"netrwSettings",
	"netrwFileHandlers",
	"matchit",
	"matchparen",
	"tar",
	"tarPlugin",
	"rrhelper",
	"vimball",
	"vimballPlugin",
	"zip",
	"zipPlugin",
	"syntax_completion",
	"spellfile_plugin",
	"sql_completion",
}

for _, plugin in pairs(disabled_built_ins) do
	g["loaded_" .. plugin] = 1
end

-- option settings

local options = {
	autochdir = true,
	completeopt = { "menu", "menuone", "noselect" },
	cursorline = true,
	expandtab = true,
	foldcolumn = "1",
	foldlevel = 1,
	ignorecase = true,
	linebreak = true,
	number = true,
	relativenumber = true,
	shiftwidth = 4,
	showmatch = true,
	smartcase = true,
	smartindent = true,
	spelllang = { "en_ca", "cjk" },
	splitbelow = true,
	splitright = true,
	tabstop = 4,
	termguicolors = true,
	laststatus = 3,
}

for k, v in pairs(options) do
	o[k] = v
end

--append
o.iskeyword:append({ "-" })
o.clipboard:append({ "unnamedplus" })

-- vertical and horizontal line settings
o.fillchars = {
	horiz = "─",
	horizup = "┴",
	horizdown = "┬",
	vert = "│",
	vertleft = "┤",
	vertright = "├",
	verthoriz = "┼",
}
