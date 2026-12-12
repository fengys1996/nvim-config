local bin_path = vim.fs.joinpath(require("paths").mason_root, "bin", "gopls")

return {
	cmd = { bin_path },
	filetypes = { 'go' },
	root_markers = { '.git', 'go.sum', 'go.mod' },
}
