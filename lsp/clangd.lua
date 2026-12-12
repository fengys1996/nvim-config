local bin_path = vim.fs.joinpath(require("paths").mason_root, "bin", "clangd")

return {
	cmd = { bin_path },
	root_markers = { '.clangd', 'compile_commands.json', '.git' },
	filetypes = { 'c', 'cpp' },
}
