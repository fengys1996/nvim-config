local illuminate = function()
    local status, illuminate = pcall(require, "illuminate")
    if not status then
        vim.notify("not found illuminate")
    end

    illuminate.configure({
        -- ordered by priority
        providers = {
            -- 'lsp',
            -- 'treesitter',
            'regex',
        },
        -- milliseconds
        delay = 100,
        filetype_overrides = {},
        filetypes_denylist = {
            'dirvish',
            'fugitive',
            'NvimTree',
            'qf',
            'Outline',
        },
        filetypes_allowlist = {},
        modes_denylist = {},
        modes_allowlist = {},
        providers_regex_syntax_denylist = {},
        providers_regex_syntax_allowlist = {},
        under_cursor = true,
        large_file_cutoff = 100000,
        large_file_overrides = nil,
        min_count_to_highlight = 2,
    })

    require("custom.illuminate_diff")

    local function reference_command(name, jump)
        vim.api.nvim_create_user_command(name, function(opts)
            local arg = opts.args
            if arg ~= "" and arg ~= "true" and arg ~= "false" then
                error(name .. " expects true or false")
            end
            jump(arg == "true")
        end, { nargs = "?" })
    end

    reference_command("IllNext", illuminate.goto_next_reference)
    reference_command("IllPre", illuminate.goto_prev_reference)
    vim.api.nvim_create_user_command("IllToggle", "IlluminateToggle", {})
    vim.api.nvim_create_user_command("IllFreeze", illuminate.freeze_buf, {})
    vim.api.nvim_create_user_command("IllUnfreeze", illuminate.unfreeze_buf, {})
    vim.api.nvim_create_user_command("IllToLocallist", function()
        local bufnr = vim.api.nvim_get_current_buf()
        local references = require("illuminate.reference").buf_get_references(bufnr)
        if #references == 0 then
            vim.notify("No Illuminate references in this buffer")
            return
        end

        local items = {}
        for _, reference in ipairs(references) do
            local start = reference[1]
            local lnum = start[1] + 1
            table.insert(items, {
                bufnr = bufnr,
                lnum = lnum,
                col = start[2] + 1,
                text = vim.fn.getline(lnum),
            })
        end

        vim.fn.setloclist(0, {}, " ", { title = "Illuminate references", items = items })
        vim.cmd("lopen")
    end, {})
end

local symbols = {
    outline_window = {
        position = "right",
        split_command = "rightbelow vsplit",
        show_numbers = true,
        show_relative_numbers = true,
        width = 20,
    },
    symbol_folding = {
        autofold_depth = false,
        auto_unfold = {
            hovered = true,
            only = true,
        },
    },
}

local config_hop = function()
    local hop = require("hop")
    hop.setup()
end

local config_mark = function()
    local opt = {
        default_mappings = true,
        mappings = {}
    };

    require 'marks'.setup(opt)
end

local ufo = function()
    vim.o.foldlevel = 99
    vim.o.foldlevelstart = 99
    vim.o.foldenable = true

    local status, ufo = pcall(require, "ufo")

    if not status then
        vim.notify("not found ufo")
        return
    end

    vim.keymap.set('n', 'zR', ufo.openAllFolds)
    vim.keymap.set('n', 'zM', ufo.closeAllFolds)
    vim.keymap.set('n', 'zr', ufo.openFoldsExceptKinds)
    vim.keymap.set('n', 'zm', ufo.closeFoldsWith)

    ufo.setup({
        provider_selector = function(_, _, _)
            return { 'treesitter', 'indent' }
        end
    })
end

local big_file = function()
    require("bigfile").setup {
        -- 2MB
        -- size of the file in MiB, the plugin round file sizes to the closest
        -- MiB
        filesize = 2,
        pattern = { "*" },
        features = {
            "lsp",
            "treesitter",
        },
    }
end

return {
    {
        "keaising/im-select.nvim",
        main = "im_select",
        opts = {
            set_default_events = { "InsertLeave", "CmdlineLeave", "TermLeave" },
            set_previous_events = { "InsertEnter", "TermEnter" },
        },
    },
    {
        "smoka7/hop.nvim",
        tag = "v2.7.2",
        keys = {
            {
                "f",
                function()
                    require("hop").hint_char1({ current_line_only = true })
                end,
                mode = { "n", "x", "o" },
                desc = "Hop char current line",
            },
            {
                "s",
                function()
                    require("hop").hint_char2({})
                end,
                mode = { "n", "x", "o" },
                desc = "Hop 2 chars",
            },
            {
                "S",
                function()
                    require("hop").hint_char2({ multi_windows = true })
                end,
                mode = { "n", "x", "o" },
                desc = "Hop 2 chars multi-window",
            },
            {
                "t",
                function()
                    require("hop").hint_char1({
                        current_line_only = true,
                        hint_offset = -1,
                    })
                end,
                mode = { "n", "x", "o" },
                desc = "Hop till char current line",
            },
        },
        config = config_hop,
    },
    {
        "kylechui/nvim-surround",
        version = "^3.0.0",
        event = "VeryLazy",
        config = function()
            require("nvim-surround").setup({})
        end
    },
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = true,
    },
    {
        "TheBlob42/houdini.nvim",
        config = function()
            require('houdini').setup {
                mappings = { 'jk' },
                escape_sequences = { t = false },
            }
        end,
    },
    {
        "RRethy/vim-illuminate",
        enabled = true,
        event = { "BufReadPost", "BufNewFile" },
        cmd = { "IllNext", "IllPre", "IllToggle", "IllFreeze", "IllUnfreeze", "IllToLocallist" },
        config = illuminate,
    },
    {
        "hedyhli/outline.nvim",
        enabled = true,
        lazy = true,
        keys = {
            { "<leader>n", "<cmd>Outline<cr>", mode = "n" },
            { "<A-N>", "<cmd>Outline<cr>", mode = { "n", "i", "t" } },
        },
        opts = symbols,
    },
    ---------------------- fold ----------------------
    {
        "kevinhwang91/nvim-ufo",
        enabled = true,
        event = "BufEnter",
        dependencies = { "kevinhwang91/promise-async" },
        config = ufo,
    },
    {
        "LunarVim/bigfile.nvim",
        event = "BufEnter",
        config = big_file,
    }
}
