vim.loader.enable()
-- Workaround (2026-12-17): Neovim 0.13.x segfaulted in tree-sitter (ts_decode_utf8,
-- null read) when a buffer changed during background parsing, e.g. a file reloaded
-- after an external edit. Parse synchronously instead. Remove once fixed upstream.
vim.g._ts_force_sync_parsing = true
require('base-opt')
require('lazy_bootstrap')
require('autocmds')
require('config')
require('keymap')
