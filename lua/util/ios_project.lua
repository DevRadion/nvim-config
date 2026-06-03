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

local function git(args, root)
	local command = { "git", "-C", root }
	vim.list_extend(command, args)
	local output = vim.fn.system(command)
	return vim.v.shell_error == 0, vim.trim(output)
end

local function append_unique(path, lines)
	local existing = {}
	if vim.fn.filereadable(path) == 1 then
		for _, line in ipairs(vim.fn.readfile(path)) do
			existing[line] = true
		end
	end

	local additions = {}
	for _, line in ipairs(lines) do
		if not existing[line] then
			table.insert(additions, line)
		end
	end

	if #additions == 0 then
		return 0
	end

	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	vim.fn.writefile(additions, path, "a")
	return #additions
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

function M.setup_build_server()
	if vim.fn.executable("xcode-build-server") == 0 then
		notify("xcode-build-server is not installed. Run: brew install xcode-build-server", vim.log.levels.ERROR)
		return
	end

	local root = project_root()
	local project_flag, project_path = find_project_file(root)
	if not project_flag then
		notify("No .xcworkspace or .xcodeproj found under " .. root, vim.log.levels.ERROR)
		return
	end

	local scheme = vim.g.xcodebuild_scheme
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
		local output = vim.fn.system(command)
		if vim.v.shell_error == 0 then
			notify("Created buildServer.json for " .. selected_scheme)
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

local function tracked_project_metadata(root)
	local candidates = vim.fs.find(function(name, path)
		local full_path = path .. "/" .. name
		return full_path:match("%.xcodeproj/project%.pbxproj$") or full_path:match("Package%.resolved$")
	end, { path = root, type = "file", limit = math.huge })

	local tracked = {}
	for _, path in ipairs(candidates) do
		local relative = vim.fs.relpath(root, path) or path
		local ok = git({ "ls-files", "--error-unmatch", relative }, root)
		if ok then
			table.insert(tracked, relative)
		end
	end
	return tracked
end

function M.local_dev_ignore(apply_skip_worktree)
	local root = project_root()
	local ok = git({ "rev-parse", "--is-inside-work-tree" }, root)
	if not ok then
		notify(root .. " is not a git repository", vim.log.levels.ERROR)
		return
	end

	local added = append_unique(root .. "/.git/info/exclude", {
		"# Local Neovim iOS workflow",
		"buildServer.json",
		".nvim/",
		"xcuserdata/",
		"*.xcuserstate",
	})

	local tracked = tracked_project_metadata(root)
	if apply_skip_worktree then
		for _, path in ipairs(tracked) do
			git({ "update-index", "--skip-worktree", path }, root)
		end
		notify(
			("Updated .git/info/exclude (%d new lines) and marked %d tracked Xcode metadata files skip-worktree"):format(
				added,
				#tracked
			)
		)
		return
	end

	local message = ("Updated .git/info/exclude (%d new lines). Hot-reload SPM packages still modify tracked Xcode files."):format(
		added
	)
	if #tracked > 0 then
		message = message
			.. " Run :IosLocalDevIgnore! to mark project.pbxproj/Package.resolved skip-worktree locally, and :IosLocalDevUnignore to undo it."
	end
	notify(message)
end

function M.local_dev_unignore()
	local root = project_root()
	local tracked = tracked_project_metadata(root)
	for _, path in ipairs(tracked) do
		git({ "update-index", "--no-skip-worktree", path }, root)
	end
	notify(("Removed skip-worktree from %d tracked Xcode metadata files"):format(#tracked))
end

function M.setup()
	vim.api.nvim_create_user_command("IosSetupBuildServer", M.setup_build_server, {
		desc = "Create buildServer.json for sourcekit-lsp with xcode-build-server",
	})

	vim.api.nvim_create_user_command("IosLocalDevIgnore", function(opts)
		M.local_dev_ignore(opts.bang)
	end, {
		bang = true,
		desc = "Ignore local iOS Neovim artifacts; bang also marks Xcode metadata skip-worktree",
	})

	vim.api.nvim_create_user_command("IosLocalDevUnignore", M.local_dev_unignore, {
		desc = "Undo local skip-worktree marks for Xcode metadata",
	})
end

return M
