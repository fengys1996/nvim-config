local bin_path = vim.fs.joinpath(require("paths").mason_root, "bin", "erlang_ls")

return {
	cmd = { bin_path },
	filetypes = { 'erlang' },
	root_markers = { '.git' },
}
