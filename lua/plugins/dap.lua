return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"wojciech-kulik/xcodebuild.nvim",
		"nvim-neotest/nvim-nio",
		"rcarriga/nvim-dap-ui",
	},
	keys = {
		{ "<leader>dd", desc = "Build & Debug" },
		{ "<leader>dr", desc = "Debug Without Building" },
		{ "<leader>dt", desc = "Debug Tests" },
		{ "<leader>dT", desc = "Debug Class Tests" },
		{ "<leader>b", desc = "Toggle Breakpoint" },
		{ "<leader>B", desc = "Toggle Message Breakpoint" },
		{ "<leader>dx", desc = "Terminate Debugger" },
	},
	config = function()
		local xcodebuild = require("xcodebuild.integrations.dap")
		xcodebuild.setup()

		vim.keymap.set("n", "<leader>dd", xcodebuild.build_and_debug, { desc = "Build & Debug" })
		vim.keymap.set("n", "<leader>dr", xcodebuild.debug_without_build, { desc = "Debug Without Building" })
		vim.keymap.set("n", "<leader>dt", xcodebuild.debug_tests, { desc = "Debug Tests" })
		vim.keymap.set("n", "<leader>dT", xcodebuild.debug_class_tests, { desc = "Debug Class Tests" })
		vim.keymap.set("n", "<leader>b", xcodebuild.toggle_breakpoint, { desc = "Toggle Breakpoint" })
		vim.keymap.set("n", "<leader>B", xcodebuild.toggle_message_breakpoint, { desc = "Toggle Message Breakpoint" })
		vim.keymap.set("n", "<leader>dx", xcodebuild.terminate_session, { desc = "Terminate Debugger" })
	end,
}
