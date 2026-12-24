local api = vim.api
local columns_hidden = false
local hidden = { number = false, relativenumber = false, signcolumn = "no" }

local function toggle_bar(option, fallback)
    local previous
    return function()
        if vim.o[option] == 0 then
            vim.o[option] = previous or fallback
            return
        end
        previous = vim.o[option]
        vim.o[option] = 0
    end
end

local function is_editor(win, buf)
    if vim.bo[buf].buftype ~= "" or api.nvim_win_get_config(win).relative ~= "" then
        return false
    end
    if vim.wo[win].diff or vim.bo[buf].filetype:match("^Diffview") then
        return false
    end
    local diffview = package.loaded["diffview.lib"]
    return not (diffview and diffview.tabpage_to_view(api.nvim_win_get_tabpage(win)))
end

local function columns(win)
    local opts = vim.wo[win]
    return { number = opts.number, relativenumber = opts.relativenumber, signcolumn = opts.signcolumn }
end

-- Neovim remembers local window options separately for each buffer.
local function sync_window(win, hide)
    local buf = api.nvim_win_get_buf(win)
    local key = "saved_columns_" .. buf
    local saved = vim.w[win][key]
    if not hide and not saved then
        return
    end
    if not is_editor(win, buf) then
        return
    end

    if hide and not saved then
        saved = columns(win)
        -- A split inherits the source window's already hidden columns.
        if vim.deep_equal(saved, hidden) then
            for _, other in ipairs(vim.fn.win_findbuf(buf)) do
                if vim.w[other][key] then
                    saved = vim.w[other][key]
                    break
                end
            end
        end
        vim.w[win][key] = saved
    end

    local state = hide and hidden or saved
    local opts = vim.wo[win][0]
    opts.number = state.number
    opts.relativenumber = state.relativenumber
    opts.signcolumn = state.signcolumn
    if not hide then
        vim.w[win][key] = nil
    end
end

local function set_hidden(value)
    columns_hidden = value
    for _, win in ipairs(api.nvim_list_wins()) do
        sync_window(win, columns_hidden)
    end
end

local group = api.nvim_create_augroup("ToggleColumns", { clear = true })
-- Restore before a buffer switch. If only focus moves, WinLeave hides
-- the columns again in the window that remains visible.
api.nvim_create_autocmd("BufLeave", {
    group = group,
    callback = function()
        sync_window(api.nvim_get_current_win(), false)
    end,
})
api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "WinLeave" }, {
    group = group,
    callback = function()
        sync_window(api.nvim_get_current_win(), columns_hidden)
    end,
})

-- Restore local options before Neovim saves them and discards the window.
api.nvim_create_autocmd("WinClosed", {
    group = group,
    callback = function(event)
        sync_window(tonumber(event.match), false)
    end,
})

api.nvim_create_user_command("ToggleTabLine", toggle_bar("showtabline", 2), {})
api.nvim_create_user_command("ToggleStatusLine", toggle_bar("laststatus", 3), {})
api.nvim_create_user_command("ToggleNumCol", function() set_hidden(not columns_hidden) end, {})
