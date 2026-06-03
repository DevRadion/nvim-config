return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local lint = require("lint")

		lint.linters_by_ft = {
			javascript = { "oxlint", "biomejs" },
			typescript = { "oxlint", "biomejs" },
			javascriptreact = { "oxlint", "biomejs" },
			typescriptreact = { "oxlint", "biomejs" },
			svelte = { "biomejs" },
			python = { "ruff" },
			swift = { "swiftlint" },
			go = { "golangcilint" },
		}

		local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = lint_augroup,
			callback = function()
				if vim.endswith(vim.fn.bufname(), "swiftinterface") then
					return
				end

				lint.try_lint()
			end,
		})

		vim.keymap.set("n", "<leader>l", function()
			lint.try_lint()
		end, { desc = "Trigger linting for current file" })
	end,
}
