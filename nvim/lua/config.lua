-- Plain settings that don't need a plugin loaded.
-- Plugin setup lives in each plugin's spec in lazy_plugins.lua.
local g = vim.g

-- folding
g.markdown_folding = 1

-- search engines (\saw looks up the word under the cursor)
g.browser_search_engines = {
	dictcom = "https://www.dictionary.com/browse/%s",
	cambridge_j = "https://dictionary.cambridge.org/us/dictionary/english-japanese/%s",
	cambridge = "https://dictionary.cambridge.org/us/dictionary/english/%s",
}
g.browser_search_default_engine = "cambridge"

-- diagnostics
vim.diagnostic.config({
	virtual_text = true,
	signs = true,
	underline = false,
	update_in_insert = true,
})
