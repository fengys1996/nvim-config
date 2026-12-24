local api = vim.api
local M = {}

local function enter()
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.foldcolumn = "0"
    vim.wo.signcolumn = "no"
    if api.nvim_get_chan_info(vim.bo.channel).exitcode == -1 then
        vim.cmd.startinsert()
    end
end

function M.open()
    vim.cmd.terminal()
    vim.bo.bufhidden = "hide"
    api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, { buffer = 0, callback = enter })
    enter()
end

function M.tab()
    vim.cmd.tabnew()
    M.open()
end

function M.horizontal()
    vim.cmd("botright " .. math.floor(vim.o.lines * 0.3) .. "new")
    M.open()
end

function M.vertical()
    vim.cmd("botright " .. math.floor(vim.o.columns * 0.5) .. "vnew")
    M.open()
end

local function select_terminal(prompt)
    local entry = require("telescope.actions.state").get_selected_entry()
    if not entry then
        return
    end
    require("telescope.actions").close(prompt)
    local buf = entry.value
    if not api.nvim_buf_is_valid(buf) then
        return
    end
    local win = vim.fn.win_findbuf(buf)[1]
    if win then
        api.nvim_set_current_win(win)
    else
        api.nvim_set_current_buf(buf)
    end
end

function M.find()
    local terminals = {}
    for _, buf in ipairs(api.nvim_list_bufs()) do
        if api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == "terminal" then
            local title = vim.b[buf].term_title or api.nvim_buf_get_name(buf)
            local label = ("[%d] %s"):format(buf, title)
            table.insert(terminals, { value = buf, bufnr = buf, display = label, ordinal = label })
        end
    end
    if #terminals == 0 then
        vim.notify("No terminals open")
        return
    end

    require("telescope.pickers").new({}, {
        prompt_title = "Terminals",
        finder = require("telescope.finders").new_table({
            results = terminals,
            entry_maker = function(entry) return entry end,
        }),
        sorter = require("telescope.config").values.generic_sorter({}),
        attach_mappings = function()
            require("telescope.actions").select_default:replace(select_terminal)
            return true
        end,
    }):find()
end

return M
