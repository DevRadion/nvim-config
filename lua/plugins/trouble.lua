return {
	"folke/trouble.nvim",
	cmd = "Trouble",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	keys = {
		{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
		{ "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
		{ "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
		{ "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
	},
	opts = {
		auto_open = false,
		auto_close = false,
		auto_preview = true,
		auto_jump = false,
		mode = "quickfix",
		severity = vim.diagnostic.severity.ERROR,
		cycle_results = false,
	},
	config = function(_, opts)
		require("trouble").setup(opts)
	end,
}
