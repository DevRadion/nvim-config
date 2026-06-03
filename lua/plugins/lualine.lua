return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local function xcodebuild_device()
			if not vim.g.xcodebuild_device_name or not vim.g.xcodebuild_platform then
				return ""
			end

			if vim.g.xcodebuild_platform == "macOS" then
				return " macOS"
			end

			local device_icon = ""
			if vim.g.xcodebuild_platform:match("watch") then
				device_icon = "􀟤"
			elseif vim.g.xcodebuild_platform:match("tv") then
				device_icon = "􀡴 "
			elseif vim.g.xcodebuild_platform:match("vision") then
				device_icon = "􁎖 "
			end

			if vim.g.xcodebuild_os then
				return device_icon .. " " .. vim.g.xcodebuild_device_name .. " (" .. vim.g.xcodebuild_os .. ")"
			end

			return device_icon .. " " .. vim.g.xcodebuild_device_name
		end

		require("lualine").setup({
			options = {
				theme = "auto",
				globalstatus = true,
				component_separators = "",
				section_separators = "",
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = { "branch", "diff", "diagnostics" },
				lualine_c = { { "filename", path = 1 } },
				lualine_x = {
					{
						function()
							return vim.g.xcodebuild_last_status and (" " .. vim.g.xcodebuild_last_status) or ""
						end,
						color = { fg = "Gray" },
					},
					{
						function()
							return vim.g.xcodebuild_test_plan and ("󰙨 " .. vim.g.xcodebuild_test_plan) or ""
						end,
						color = { fg = "#a6e3a1" },
					},
					{ xcodebuild_device, color = { fg = "#f9e2af" } },
					"filetype",
				},
				lualine_y = { "progress" },
				lualine_z = { "location" },
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = { { "filename", path = 1 } },
				lualine_x = { "location" },
				lualine_y = {},
				lualine_z = {},
			},
			extensions = { "lazy" },
		})
	end,
}
