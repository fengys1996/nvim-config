local api = vim.api

-- Match the active tmux window and keep the rest of the bar white.
local function set_highlights()
    api.nvim_set_hl(0, "TabLineSel", { bg = "#607c66", fg = "#ffffff", bold = true })
    api.nvim_set_hl(0, "TabLine", { bg = "#ffffff", fg = "#3a454a" })
    api.nvim_set_hl(0, "TabLineFill", { bg = "#ffffff", fg = "#a0a0a0" })
end

set_highlights()
api.nvim_create_autocmd("ColorScheme", {
    group = api.nvim_create_augroup("CustomTabline", { clear = true }),
    callback = set_highlights,
})

local function tab_label(tab)
    local diffview = package.loaded["diffview.lib"]
    local is_diff = diffview and diffview.tabpage_to_view(tab)
    local has_fugitive, has_fish, modified = false, false, false

    for _, win in ipairs(api.nvim_tabpage_list_wins(tab)) do
        if api.nvim_win_get_config(win).relative == "" then
            local buf = api.nvim_win_get_buf(win)
            local opts = vim.bo[buf]
            local ft = opts.filetype
            local name = api.nvim_buf_get_name(buf)
            modified = modified or opts.modified

            if ft:match("^Diffview") or name:match("^diffview://") then
                is_diff = true
            elseif ft:match("^fugitive") or name:match("^fugitive://") then
                has_fugitive = true
            elseif opts.buftype == "terminal" and name:match("//%d+:[^%s]*%f[%w]fish%f[%W]") then
                has_fish = true
            end
        end
    end

    local label = is_diff and "diff" or has_fugitive and "fugitive" or has_fish and "fish"
    if not label then
        local buf = api.nvim_win_get_buf(api.nvim_tabpage_get_win(tab))
        local filename = vim.fn.fnamemodify(api.nvim_buf_get_name(buf), ":t")
        label = filename ~= "" and filename or "[No Name]"
    end
    return label:gsub("%%", "%%%%") .. (modified and " +" or "")
end

return function()
    local current = api.nvim_get_current_tabpage()
    local tabs = {}
    for index, tab in ipairs(api.nvim_list_tabpages()) do
        local hl = tab == current and "TabLineSel" or "TabLine"
        tabs[index] = string.format("%%#%s#%%%dT %d %s %%T", hl, index, index, tab_label(tab))
    end
    return table.concat(tabs, "%#TabLineFill#│") .. "%#TabLineFill#"
end
