-- Sync clipboard
vim.schedule(function()
	vim.opt.clipboard = "unnamedplus"
end)

vim.fn.timer_start(2000, function()
	vim.cmd("silent! checktime")
end, { ["repeat"] = -1 })

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd({ "FileType" }, {
	group = vim.api.nvim_create_augroup("json_conceal", { clear = true }),
	pattern = { "json", "jsonc", "json5" },
	callback = function()
		vim.opt_local.conceallevel = 0
	end,
})

-- resize splits if window got resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
	group = vim.api.nvim_create_augroup("resize_splits", { clear = true }),
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("wrap_spell", { clear = true }),
	pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Restore line numbers when returning from special plugin windows (e.g. neo-tree)
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
	group = vim.api.nvim_create_augroup("restore_line_numbers", { clear = true }),
	callback = function(args)
		local buftype = vim.bo[args.buf].buftype
		local filetype = vim.bo[args.buf].filetype
		if buftype ~= "" or filetype == "neo-tree" then
			return
		end

		if vim.o.number then
			vim.wo.number = true
		end
		if vim.o.relativenumber then
			vim.wo.relativenumber = true
		end
	end,
})
