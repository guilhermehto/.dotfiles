return {
	"rebelot/kanagawa.nvim",
	lazy = false,
	priority = 1000,
	config = function()
		vim.opt.termguicolors = true -- enable true colors
		vim.cmd.colorscheme("kanagawa-wave")
	end,
}
