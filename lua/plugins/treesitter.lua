return {
	"nvim-treesitter/nvim-treesitter",
	event = { "BufReadPre", "BufNewFile" },
	build = ":TSUpdate",
	config = function()
		local parser_install_dir = vim.fn.stdpath("data") .. "/treesitter"
		vim.fn.mkdir(parser_install_dir, "p")
		vim.opt.runtimepath:append(parser_install_dir)

		local treesitter = require("nvim-treesitter.configs")

		-- No dedicated ObjC grammar exists; reuse C parser for syntax highlighting
		vim.treesitter.language.register("c", { "objc", "objcpp" })

		treesitter.setup({
			parser_install_dir = parser_install_dir,
			highlight = {
				enable = true,
			},
			indent = { enable = true },
			ensure_installed = {
				"json",
				"javascript",
				"typescript",
				"tsx",
				"yaml",
				"html",
				"css",
				"prisma",
				"markdown",
				"markdown_inline",
				"svelte",
				"graphql",
				"bash",
				"lua",
				"vim",
				"dockerfile",
				"gitignore",
				"query",
				"vimdoc",
				"c",
				"cpp",
				"rust",
				"go",
				"gomod",
				"gowork",
			},
			incremental_selection = {
				enable = true,
				keymaps = {
					init_selection = "<C-space>",
					node_incremental = "<C-space>",
					scope_incremental = false,
					node_decremental = "<bs>",
				},
			},
		})
	end,
}
