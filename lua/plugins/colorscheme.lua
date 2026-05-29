return {
	{
		"ydkulks/cursor-dark.nvim",
		lazy = false,
		priority = 1000,
	},
	{
		"navarasu/onedark.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("theme").apply()
		end,
	},
}
