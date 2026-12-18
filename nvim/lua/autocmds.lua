local fn = vim.fn
local bo = vim.bo
local api = vim.api
local ol = vim.opt_local
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd
local opt = { clear = true }

-- auto write
augroup('AutoSave', opt )
autocmd(
    { 'BufLeave', 'FocusLost' },
    {
        group = 'AutoSave',
        callback = function()
            if bo.modified and not bo.readonly and
            fn.expand("%") ~= "" and bo.buftype == "" then
                api.nvim_command('silent update')
            end
        end,
    }
)

-- spellcheck and soft wrapping for text files
augroup('Spell', opt )
autocmd(
    'FileType',
    {
        group = 'Spell',
        pattern = { 'markdown', 'html', 'gitcommit', 'mail', 'quarto', 'rmd' },
        callback = function()
            ol.tw = 0
            ol.spell = true
        end,
    }
)

-- resize splits if window got resized
augroup('Resize', opt)
autocmd(
    'VimResized',
    {
        group = 'Resize',
        command = 'tabdo wincmd =',
    }
)

-- strip tailing white space
-- The "e" flag tells ":substitute" that not finding a match is not an error.
-- % apply to entire file
-- s search and replace
-- /\s\+$/ regex for one or more whitespace characters followed by the end of a line
-- // replacement value of an empty string
augroup('format', opt)
autocmd(
    "BufWritePre",
    {
        group = 'format',
        pattern = { "*" },
        callback = function()
            -- markdown uses two trailing spaces as a hard line break
            if bo.filetype == "markdown" or bo.binary or not bo.modifiable then
                return
            end
            local view = fn.winsaveview()
            vim.cmd([[keeppatterns %s/\s\+$//e]])
            fn.winrestview(view)
        end,
    }
)

-- ]] / [[ jump to the next / previous slide (## heading) in quarto files.
-- Neovim only maps these for markdown. "##" comments in code chunks are skipped.
local function jump_slide(dir)
    local slides, fence = {}, nil
    for i, line in ipairs(api.nvim_buf_get_lines(0, 0, -1, false)) do
        local ticks = line:match("^%s*(```+)") or line:match("^%s*(~~~+)")
        if fence then
            if ticks and vim.startswith(ticks, fence) and line:match("^%s*[`~]+%s*$") then
                fence = nil
            end
        elseif ticks then
            fence = ticks
        elseif line:match("^##%s") then
            slides[#slides + 1] = i
        end
    end
    local cur, count, target = fn.line("."), vim.v.count1, nil
    for i = dir > 0 and 1 or #slides, dir > 0 and #slides or 1, dir do
        if (slides[i] - cur) * dir > 0 then
            target, count = slides[i], count - 1
            if count == 0 then break end
        end
    end
    if target then
        vim.cmd("normal! m'") -- so <C-o> jumps back
        api.nvim_win_set_cursor(0, { target, 0 })
        vim.cmd("normal! zv") -- open folds at the slide
    end
end

augroup('QuartoSlides', opt)
autocmd(
    'FileType',
    {
        group = 'QuartoSlides',
        pattern = 'quarto',
        callback = function(args)
            local modes = { 'n', 'x', 'o' }
            vim.keymap.set(modes, ']]', function() jump_slide(1) end, { buffer = args.buf, desc = 'Next slide' })
            vim.keymap.set(modes, '[[', function() jump_slide(-1) end, { buffer = args.buf, desc = 'Previous slide' })
        end,
    }
)
