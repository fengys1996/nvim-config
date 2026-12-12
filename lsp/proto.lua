local bin_path = vim.fs.joinpath(require("paths").mason_root, "bin", "protols")

return {
	cmd = { bin_path },
	filetypes = { 'proto' },
	root_markers = { '.git' },
}
