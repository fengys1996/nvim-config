local config_dir = vim.fn.stdpath("config")
vim.opt.runtimepath:append(vim.fs.joinpath(vim.fs.dirname(config_dir), "nvim-rs"))
