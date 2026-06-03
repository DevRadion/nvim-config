local M = {}

local function cwd()
	return (vim.uv or vim.loop).cwd()
end

local function project_root()
	return vim.fs.root(cwd(), { ".git", "buildServer.json", "Package.swift" }) or cwd()
end

local function notify(message, level)
	vim.notify(message, level or vim.log.levels.INFO, { title = "iOS local workflow" })
end

local function restart_sourcekit()
	if vim.fn.has("nvim-0.12") == 1 and pcall(vim.cmd, "lsp restart sourcekit") then
		return
	end

	for _, client in ipairs(vim.lsp.get_clients({ name = "sourcekit" })) do
		client.stop(true)
	end
end

local function find_first(root, patterns)
	for _, pattern in ipairs(patterns) do
		local matches = vim.fs.find(function(name)
			return name:match(pattern) ~= nil
		end, { path = root, type = "directory", limit = 1 })

		if matches[1] then
			return matches[1]
		end
	end
end

local function find_project_file(root)
	local workspace = find_first(root, { "%.xcworkspace$" })
	if workspace then
		return "-workspace", workspace
	end

	local project = find_first(root, { "%.xcodeproj$" })
	if project then
		return "-project", project
	end
end

local function build_server_path(root)
	return root .. "/buildServer.json"
end

local function read_project_settings(root)
	local path = root .. "/.nvim/xcodebuild/settings.json"
	if vim.fn.filereadable(path) == 0 then
		return {}
	end

	local ok, settings = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
	if ok and type(settings) == "table" then
		return settings
	end

	return {}
end

local pending_build_server_roots = {}
local missing_build_server_setup_roots = {}

function M.ensure_build_server(root)
	if vim.fn.filereadable(build_server_path(root)) == 1 or pending_build_server_roots[root] then
		return
	end

	if vim.fn.executable("xcode-build-server") == 0 then
		if not missing_build_server_setup_roots[root] then
			missing_build_server_setup_roots[root] = true
			notify(
				"xcode-build-server is required for SourceKit in Xcode projects. Run: brew install xcode-build-server",
				vim.log.levels.ERROR
			)
		end
		return
	end

	local settings = read_project_settings(root)
	local project_flag, project_path = find_project_file(root)
	project_path = settings.projectFile or project_path
	if project_path then
		project_flag = project_path:match("%.xcodeproj/?$") and "-project" or "-workspace"
	end

	local scheme = settings.scheme or vim.g.xcodebuild_scheme
	if not project_path or not scheme or scheme == "" then
		if not missing_build_server_setup_roots[root] then
			missing_build_server_setup_roots[root] = true
			notify(
				"Run :XcodebuildSetup or :IosSetupBuildServer so SourceKit can resolve this Xcode project",
				vim.log.levels.WARN
			)
		end
		return
	end

	pending_build_server_roots[root] = true
	vim.system(
		{ "xcode-build-server", "config", project_flag, project_path, "-scheme", scheme },
		{ cwd = root, text = true },
		function(result)
			vim.schedule(function()
				pending_build_server_roots[root] = nil
				local output = vim.trim((result.stdout or "") .. (result.stderr or ""))
				if result.code == 0 then
					notify("Created buildServer.json for " .. scheme .. "; restarting SourceKit-LSP")
					restart_sourcekit()
				else
					notify(output ~= "" and output or "Failed to create buildServer.json", vim.log.levels.ERROR)
				end
			end)
		end
	)
end

function M.setup_build_server()
	if vim.fn.executable("xcode-build-server") == 0 then
		notify("xcode-build-server is not installed. Run: brew install xcode-build-server", vim.log.levels.ERROR)
		return
	end

	local root = project_root()
	local settings = read_project_settings(root)
	local project_flag, project_path = find_project_file(root)
	project_path = settings.projectFile or project_path
	if project_path then
		project_flag = project_path:match("%.xcodeproj/?$") and "-project" or "-workspace"
	end
	if not project_flag then
		notify("No .xcworkspace or .xcodeproj found under " .. root, vim.log.levels.ERROR)
		return
	end

	local scheme = settings.scheme or vim.g.xcodebuild_scheme
	local run = function(selected_scheme)
		if not selected_scheme or selected_scheme == "" then
			notify("A scheme is required to create buildServer.json", vim.log.levels.ERROR)
			return
		end

		local command = {
			"xcode-build-server",
			"config",
			project_flag,
			project_path,
			"-scheme",
			selected_scheme,
		}
		local result = vim.system(command, { cwd = root, text = true }):wait()
		local output = vim.trim((result.stdout or "") .. (result.stderr or ""))
		if result.code == 0 then
			notify("Created buildServer.json for " .. selected_scheme .. "; restarting SourceKit-LSP")
			restart_sourcekit()
		else
			notify(output, vim.log.levels.ERROR)
		end
	end

	if scheme and scheme ~= "" then
		run(scheme)
		return
	end

	vim.ui.input({ prompt = "Xcode scheme: " }, run)
end

function M.setup()
	vim.api.nvim_create_user_command("IosSetupBuildServer", M.setup_build_server, {
		desc = "Create buildServer.json for sourcekit-lsp with xcode-build-server",
	})
end

return M
