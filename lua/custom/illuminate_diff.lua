-- Native diff backgrounds cover Illuminate's extmarks. Window matches draw above them.
local highlight = require("illuminate.highlight")
local namespace = vim.api.nvim_create_namespace("illuminate.highlight")
local active

local function clear_matches()
    if not active then
        return
    end
    if vim.api.nvim_win_is_valid(active.win) then
        for _, id in ipairs(active.ids) do
            pcall(vim.fn.matchdelete, id, active.win)
        end
    end
    active = nil
end

local function show_matches()
    clear_matches()
    if not vim.wo.diff then
        return
    end

    local buf = vim.api.nvim_get_current_buf()
    local groups = {}
    -- Illuminate emits one extmark per line segment, with byte offsets.
    for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buf, namespace, 0, -1, { details = true })) do
        local row, col, details = mark[2], mark[3], mark[4]
        local group = details.hl_group
        groups[group] = groups[group] or {}
        table.insert(groups[group], { row + 1, col + 1, details.end_col - col })
    end

    active = { buf = buf, win = vim.api.nvim_get_current_win(), ids = {} }
    for group, positions in pairs(groups) do
        -- Keep search highlighting (priority 0) visible over references.
        table.insert(active.ids, vim.fn.matchaddpos(group, positions, -1))
    end
end

-- Follow Illuminate's asynchronous refresh, including pause and visibility changes.
local highlight_references = highlight.buf_highlight_references
highlight.buf_highlight_references = function(buf, references)
    highlight_references(buf, references)
    if vim.wo.diff and buf == vim.api.nvim_get_current_buf() then
        show_matches()
    end
end

local clear_references = highlight.buf_clear_references
highlight.buf_clear_references = function(buf)
    clear_references(buf)
    if active and active.buf == buf then
        clear_matches()
    end
end

local group = vim.api.nvim_create_augroup("IlluminateDiffMatches", { clear = true })
vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave" }, { group = group, callback = clear_matches })
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, { group = group, callback = show_matches })
vim.api.nvim_create_autocmd("OptionSet", { group = group, pattern = "diff", callback = show_matches })
