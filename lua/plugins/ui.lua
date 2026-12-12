local bqf_opts = {
    func_map = {
        open = '<CR>',
        openc = 'o',
        drop = 'O',
        split = '<C-x>',
        vsplit = '<C-v>',
        splitc = '<C-n>',
        vsplitc = '<C-b>',
        tab = 't',
        tabb = 'T',
        tabc = '<C-t>',
        tabdrop = '',
        ptogglemode = 'zp',
        ptoggleitem = 'p',
        ptoggleauto = 'P',
        pscrollup = '<C-b>',
        pscrolldown = '<C-f>',
        pscrollorig = 'zo',
        prevfile = '<C-p>',
        nextfile = '<C-n>',
        prevhist = '<',
        nexthist = '>',
        lastleave = [['"]],
        stoggleup = '<S-Tab>',
        stoggledown = '<Tab>',
        stogglevm = '<Tab>',
        stogglebuf = [['<Tab>]],
        sclear = 'z<Tab>',
        filter = 'zn',
        filterr = 'zN',
        fzffilter = 'zf'
    },
}

local dressing_opt = {
    input = {
        insert_only = false,
        start_in_insert = true,
    }
}

local lualine_opts = {
    sections = {
        lualine_c = {
            {
                'filename',
                file_status = true,
                path = 2,
                short_target = 40,
                symbols = {
                    modified = '[+]',
                    readonly = '[-]',
                    unnamed = '[No Name]',
                }
            },
        },
    },
};

return {
    ---------------------- Others ----------------------
    {
        "j-hui/fidget.nvim",
        tag = "v2.0.0",
        opts = {},
    },
    {
        "stevearc/dressing.nvim",
        enabled = true,
        opts = dressing_opt,
    },
    {
        "kevinhwang91/nvim-bqf",
        enabled = true,
        ft = "qf",
        config = function()
            require("bqf").setup(bqf_opts);
        end
    },
    ---------------------- lualine ----------------------
    {
        'nvim-lualine/lualine.nvim',
        enabled = true,
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        opts = lualine_opts,
    },
    ---------------------- markdown ----------------------
    {
        'MeanderingProgrammer/render-markdown.nvim',
        enabled = true,
        ft = { "markdown", "codecompanion" },
        opts = {
            enabled = false,
        },
    },
    {
        'stevearc/oil.nvim',
        enabled = false,
        opts = {},
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = {
            {
                "<leader>e",
                mode = { "n", "v" },
                "<cmd>Oil<cr>",
                desc = "Open Oil",
            },
        },
        lazy = false,
    },
    ---@type LazySpec
    {
        "mikavilpas/yazi.nvim",
        version = "*", -- use the latest stable version
        event = "VeryLazy",
        dependencies = {
            { "nvim-lua/plenary.nvim", lazy = true },
        },
        keys = {
            {
                "<leader>-",
                mode = { "n", "v" },
                "<cmd>Yazi<cr>",
                desc = "Open yazi at the current file",
            },
            {
                -- Open in the current working directory
                "<leader>cw",
                "<cmd>Yazi cwd<cr>",
                desc = "Open the file manager in nvim's working directory",
            },
            {
                "<c-up>",
                "<cmd>Yazi toggle<cr>",
                desc = "Resume the last yazi session",
            },
        },
        opts = {
            -- if you want to open yazi instead of netrw, see below for more info
            open_for_directories = false,
            highlight_groups = {
                hovered_buffer = { bg = Normal },
                hovered_buffer_in_same_directory = { bg = Normal },
            },
        },
        init = function()
            -- mark netrw as loaded so it's not loaded at all.
            -- More details: https://github.com/mikavilpas/yazi.nvim/issues/802
            vim.g.loaded_netrwPlugin = 1
        end,
    }
}
