local tele_shortcut_key = {
    { "<leader>fp", "<cmd>Telescope<cr>"},
    { "<leader>fh", "<cmd>lua require('telescope.builtin').pickers()<cr>" },

    { "<leader>ff", "<cmd>lua require('telescope.builtin').find_files()<cr>" },
    { "<leader>fF", ":Telescope find_files cwd=", desc = "Find files in directory" },
    { "<leader>fb", "<cmd>lua require('telescope.builtin').buffers()<cr>" },

    { "<leader>fg", "<cmd>lua require('telescope.builtin').live_grep()<cr>" },
    { "<leader>fG", ":Telescope live_grep cwd=", desc = "Grep in directory" },

    { "<leader>fe", "<cmd>lua require('telescope.builtin').oldfiles()<cr>" },
    { "<leader>fj", "<cmd>lua require('telescope.builtin').jumplist()<cr>" },
    { "<leader>fm",  "<cmd>lua require('telescope.builtin').marks()<cr>" },

    { "<leader>fs", "<cmd>lua require('telescope.builtin').lsp_dynamic_workspace_symbols()<cr>" },
    { "<leader>fd", "<cmd>lua require('telescope.builtin').lsp_document_symbols()<cr>" },

    { "<leader>ft", require("custom.terminal").find, desc = "Find terminals" },
    { "<leader>fT", "<cmd>Telescope tabs tabs<cr>", desc = "Find tabs" },
    { "<leader>gs", "<cmd>Telescope git_status<cr>", desc = "Git status" },
    { "<leader>rU", "<cmd>Telescope rust_runnables<cr>" },
}

local make_tele_key_map = function(actions)
    local keymap = {
        i = {
            -- close search window
            ["<C-c>"] = actions.close,

            -- select vertical and horizontal
            ["<C-v>"] = actions.select_vertical,
            ["<C-h>"] = actions.select_horizontal,

            -- history record
            ["<C-n>"] = actions.cycle_history_next,
            ["<C-p>"] = actions.cycle_history_prev,

            -- moving up and down
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,

            -- preview window moves up and down
            ["<C-u>"] = actions.preview_scrolling_up,
            ["<C-d>"] = actions.preview_scrolling_down,

            -- remove buffer
            ["<C-r>"] = actions.delete_buffer + actions.move_to_top,

            ["<Cs-v>"] = { "<C-r>+", type = "command" },
        },
        n = {
            -- remove buffer
            ["r"] = actions.delete_buffer + actions.move_to_top,
        }
    }
    return keymap
end

-- fzf-native lets find_files combine path filters with spaces (AND).
--   index .rs$          fuzzy-match index in paths ending in .rs
--   'init .lua$         require contiguous "init" and the .lua suffix
--   'index .rs$ !tests/ exclude paths containing tests/
--   ^src/mito2/ .rs$    match .rs files under src/mito2/ from the search root
--   .toml$ | .yaml$     match either suffix (spaces around |)
local load_fzf_native = function()
    local ok, msg = pcall(require("telescope").load_extension, "fzf")
    if not ok then
        local err_msg = "failed to load fzf native, details: " .. msg
        vim.notify(err_msg, vim.log.levels.ERROR)
        return
    end
end

local function load_extension(name)
    local ok, msg = pcall(require("telescope").load_extension, name)
    if not ok then
        vim.notify("failed to load telescope extension '" .. name .. "', details: " .. msg, vim.log.levels.ERROR)
    end
end

local function diff_git_status_file(prompt_bufnr, base)
    local entry = require("telescope.actions.state").get_selected_entry()
    if not entry then
        return
    end
    if vim.fn.filereadable(entry.path) == 0 then
        vim.notify("No working-tree file to open. See the Git Status preview.")
        return
    end

    require("telescope.actions").select_default(prompt_bufnr)
    local bufnr = vim.api.nvim_get_current_buf()
    local gitsigns = require("gitsigns")
    -- The first diff needs the index text loaded by Gitsigns' initial update.
    if not vim.wait(2000, function()
        local status = vim.b[bufnr].gitsigns_status_dict
        return status and status.changed ~= nil
    end) then
        vim.notify("Gitsigns is unavailable for " .. entry.path, vim.log.levels.WARN)
        return
    end
    if vim.api.nvim_get_current_buf() == bufnr then
        gitsigns.diffthis(base)
    end
end

local tele_config = function()
    local actions = require "telescope.actions"
    local keymap = make_tele_key_map(actions)
    local tele_opts = {
        defaults = {
            initial_mode = "normal",
            mappings = keymap,
            cache_picker = {
                num_pickers = -1,
                limit_entries = 100,
            },
        },
        pickers = {
            git_status = {
                initial_mode = "normal",
                attach_mappings = function(_, map)
                    local function diff_previous(buf)
                        diff_git_status_file(buf, "~")
                    end
                    map("n", "g", diff_git_status_file, { nowait = true })
                    map("n", "G", diff_previous)
                    map("i", "<C-g>", diff_git_status_file)
                    map("i", "<C-S-g>", diff_previous)
                    return true
                end,
            },
            -- optional themes: dropdown, cursor, ivy
            find_files = {
                theme = "ivy",
            },
            live_grep = {
                theme = "ivy",
            },
            oldfiles = {
                cwd_only = true,
            }
        },
        extensions = {
            tabs = {},
            rust_runnables = {},
        }
    };

    require("telescope").setup(tele_opts)
    load_fzf_native()
    load_extension("rust_runnables")
    load_extension("tabs")
end

return {
    {
        "nvim-telescope/telescope.nvim",
        tag = 'v0.2.1',
        dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope-fzf-native.nvim" },
        keys = tele_shortcut_key,
        config = tele_config,
    },
    -- Install native telescope sorter to significantly improve sorting performance.
    -- Note: if in freebsd, you should use gmake to build it.
    {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = 'make'
    },
    {
        "ibhagwan/fzf-lua",
        enabled = true,
        lazy = true,
        -- optional for icon support
        dependencies = { "nvim-tree/nvim-web-devicons" },
        -- or if using mini.icons/mini.nvim
        -- dependencies = { "nvim-mini/mini.icons" },
        ---@module "fzf-lua"
        ---@type fzf-lua.Config|{}
        ---@diagnostic disable: missing-fields
        opts = {}
        ---@diagnostic enable: missing-fields
    }
}
