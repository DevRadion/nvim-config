local M = {}

function M.dark()
	require("cursor-dark").setup({
		style = "dark",
	})
	require("theme.cursor_zed").apply()
end

function M.light()
	require("onedark").setup({
		style = "light",
		transparent = false,
		ending_tildes = false,
		cmp_itemkind_reverse = false,
		code_style = {
			comments = "italic",
			keywords = "none",
			functions = "none",
			strings = "none",
			variables = "none",
		},
		diagnostics = {
			darker = true,
			undercurl = true,
			background = true,
		},
	})
	require("onedark").load()
end

function M.system_appearance()
	local sysname = vim.loop.os_uname().sysname
	if sysname == "Darwin" then
		local handle = io.popen("defaults read -g AppleInterfaceStyle 2>/dev/null")
		if handle then
			local result = handle:read("*a")
			handle:close()
			if result:match("Dark") then
				return "dark"
			end
		end
		return "light"
	elseif sysname == "Linux" then
		local handle = io.popen("gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || echo 'default'")
		if handle then
			local result = handle:read("*a")
			handle:close()
			if result:match("dark") then
				return "dark"
			end
		end
		return "light"
	end
	return "dark"
end

function M.apply()
	local appearance = M.system_appearance()
	if appearance == "dark" then
		M.dark()
	else
		M.light()
	end
end

vim.api.nvim_create_user_command("ThemeRefresh", function()
	M.apply()
	vim.notify("Theme refreshed: " .. M.system_appearance())
end, { desc = "Refresh theme based on system appearance" })

return M
