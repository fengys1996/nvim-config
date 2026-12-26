local opt = { silent = true }
local map = vim.keymap.set

-- forbid recording a macro via q
map("n", "q", "", opt)
map("v", "q", "", opt)

-- go up and down
map("n", "<C-j>", "4j", opt)
map("n", "<C-k>", "4k", opt)
map("v", "<C-j>", "4j", opt)
map("v", "<C-k>", "4k", opt)

-- Window commands: press <C-w>, then one of the keys below.
-- v        Split vertically (:vsplit).
-- s        Split horizontally (:split).
-- n        Split horizontally and open a new empty buffer.
-- f        Open the file under the cursor in a split.
-- gf       Open the file under the cursor in a new tab page.
-- h/j/k/l  Focus the window to the left/below/above/right.
-- t/b      Focus the top-left/bottom-right window.
-- w/W      Cycle to the next/previous window.
-- p        Return to the previously focused window.
-- q        Quit the current window (:quit).
-- c        Close the current window (:close). Refuses to close the last one.
-- o        Keep only the current window (:only).
-- x        Exchange the current window with a neighboring window.
-- r        Rotate windows down or to the right.
-- R        Rotate windows up or to the left.
-- =        Equalize window sizes.
-- +/-      Increase/decrease window height by the count (default 1).
-- < / >    Decrease/increase window width by the count (default 1).
-- _        Maximize height, or set it to the given number of lines.
-- |        Maximize width, or set it to the given number of columns.
-- H/J/K/L  Move the current window to the far left/bottom/top/right.
-- T        Move the current window to a new tab page.

map("n", "<leader>w", "<cmd>write<cr>", opt)
-- quit current file
map("n", "<leader>q", ":q<cr>", opt)
-- close all windows
map("n", "<leader>Q", ":<C-U>qa!<cr>", opt)
-- close current buffer
map("n", "<leader>cc", ":bd!<cr>", opt)

-- split window horizontally and vertically
map("n", "<A-s>", ":vsp<cr>", opt)
map("n", "<A-S>", ":sp<cr>", opt)
-- close current window
map("n", "<A-c>", "<C-w>c", opt)

map("n", "<leader>gg", function()
    vim.cmd.DiffviewOpen()
    require("diffview.actions").focus_files()
end, { desc = "Open Diffview and focus the file panel" })
map("n", "<leader>G", ":tab G<cr>", opt)

-- Jump between tabs without leaving terminal input mode first.
for index = 1, 4 do
    map({ "n", "t" }, "<A-" .. index .. ">", function()
        if index <= vim.fn.tabpagenr("$") then
            vim.cmd.tabnext(index)
        end
    end, { desc = "Go to tab " .. index })
end
map({ "n", "t" }, "<A-n>", "<cmd>tabnext<cr>", opt)
map({ "n", "t" }, "<A-p>", "<cmd>tabprevious<cr>", opt)

-- jump between windows: alt + hjkl
map("n", "<A-h>", "<C-w>h", opt)
map("n", "<A-j>", "<C-w>j", opt)
map("n", "<A-k>", "<C-w>k", opt)
map("n", "<A-l>", "<C-w>l", opt)

map("n", "<A-H>", "<C-w>H", opt)
map("n", "<A-J>", "<C-w>J", opt)
map("n", "<A-K>", "<C-w>K", opt)
map("n", "<A-L>", "<C-w>L", opt)

-- adjust the width of the window
map("n", "<A-S-,>", "<C-w><lt>", opt)
map("n", "<A-S-.>", "<C-w>>", opt)

-- adjust the height of the window
map("n", "<A-->", "<C-w>-", opt)
map("n", "<A-S-->", "<C-w>+", opt)

local terminal = require("custom.terminal")
map("n", "<leader>tn", terminal.open, { desc = "Terminal in current window" })
map("n", "<leader>tt", terminal.tab, { desc = "Terminal in new tab" })
map("n", "<leader>th", terminal.horizontal, { desc = "Terminal below" })
map("n", "<leader>tv", terminal.vertical, { desc = "Terminal on the right" })

-- Escape to Normal mode; Alt+Esc passes Escape to the terminal.
map("t", "<Esc>", [[<C-\><C-n>]], opt)
map("t", "<A-Esc>", "<Esc>", opt)
map("t", "<A-h>", [[<C-\><C-n><C-w>h]], opt)
map("t", "<A-j>", [[<C-\><C-n><C-w>j]], opt)
map("t", "<A-k>", [[<C-\><C-n><C-w>k]], opt)
map("t", "<A-l>", [[<C-\><C-n><C-w>l]], opt)

map("v", "<leader>y", '"+y', opt)
map("n", "<leader>p", '"+p', opt)
