local function everforest()
    require("everforest").setup({
        -- Options
        -- - soft
        -- - medium
        -- - hard
        background = "medium",
        transparent_background_level = 0,
        italics = false,
        disable_italic_comments = true,
        sign_column_background = "none",
        on_highlights = function(hl, palette)
            hl.NvimTreeCursorLine = { fg = palette.None, bg = palette.bg1, sp = palette.none }
            hl.NvimTreeNormal = { fg = palette.none, bg = palette.none, sp = palette.none }
            hl.NvimTreeEndOfBuffer = { fg = palette.none, bg = palette.none, sp = palette.none }
        end,
    })
end

return {
    {
        "fengys1996/okcolors.nvim",
        enabled = true,
        name = "okcolors",
        priority = 1000,
        commit = "a859c794e3da3c67f66229958791a080d9428993"
    },
    {
        "fengys1996/nightfox.nvim",
        enabled = true,
        lazy = false,
        priority = 1000,
        config = true
    },
    {
        "sainnhe/gruvbox-material",
        enabled = false,
        lazy = false,
        priority = 1000,
        config = true
    },
    {
        "ellisonleao/gruvbox.nvim",
        enabled = true,
        lazy = false,
        priority = 1000,
        config = true
    },
    {
        "neanias/everforest-nvim",
        lazy = true,
        priority = 1000,
        config = everforest
    }
}
