local progress_handle

local function xcodebuild_jobs()
	local output = vim.fn.system({ "sysctl", "-n", "hw.ncpu" })
	local cpus = tonumber(vim.trim(output))
	return tostring(math.max(1, cpus or 1))
end

local function xcodebuild_incremental_args()
	return {
		"-parallelizeTargets",
		"-jobs",
		xcodebuild_jobs(),
		"-disableAutomaticPackageResolution",
		"-skipPackagePluginValidation",
		"-skipMacroValidation",
	}
end

local function xcodebuild_offline_enabled()
	local script = vim.fn.expand("~/Library/xcodebuild.nvim/xcodebuild_offline")
	if vim.fn.executable(script) == 0 then
		return false
	end

	local version = vim.fn.system({ "xcodebuild", "-version" }):match("Xcode%s+(%d+)")
	return tonumber(version) ~= nil and tonumber(version) < 26
end

local function is_swift_package_path(path)
	local stat = (vim.uv or vim.loop).fs_stat(path)
	local start = stat and stat.type == "directory" and path or vim.fs.dirname(path)
	if not start then
		return false
	end

	return vim.fs.find("Package.swift", {
		path = start,
		upward = true,
		type = "file",
		limit = 1,
	})[1] ~= nil
end

return {
	"wojciech-kulik/xcodebuild.nvim",
	dependencies = {
		"nvim-telescope/telescope.nvim",
		"MunifTanjim/nui.nvim",
		"nvim-neo-tree/neo-tree.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	cmd = {
		"XcodebuildSetup",
		"XcodebuildPicker",
		"XcodebuildBuild",
		"XcodebuildBuildRun",
		"XcodebuildTest",
		"XcodebuildProjectManager",
		"IosSetupBuildServer",
	},
	keys = {
		{ "<leader>X", "<cmd>XcodebuildPicker<cr>", desc = "Show Xcodebuild Actions" },
		{ "<leader>xf", "<cmd>XcodebuildProjectManager<cr>", desc = "Show Project Manager Actions" },
		{ "<leader>xb", "<cmd>XcodebuildBuild<cr>", desc = "Build Project" },
		{ "<leader>xB", "<cmd>XcodebuildBuildForTesting<cr>", desc = "Build For Testing" },
		{ "<leader>xr", "<cmd>XcodebuildBuildRun<cr>", desc = "Build & Run Project" },
		{ "<leader>xt", "<cmd>XcodebuildTest<cr>", desc = "Run Tests" },
		{ "<leader>xt", "<cmd>XcodebuildTestSelected<cr>", mode = "v", desc = "Run Selected Tests" },
		{ "<leader>xT", "<cmd>XcodebuildTestClass<cr>", desc = "Run Current Test Class" },
		{ "<leader>x.", "<cmd>XcodebuildTestRepeat<cr>", desc = "Repeat Last Test Run" },
		{ "<leader>xl", "<cmd>XcodebuildToggleLogs<cr>", desc = "Toggle Xcodebuild Logs" },
		{ "<leader>xc", "<cmd>XcodebuildToggleCodeCoverage<cr>", desc = "Toggle Code Coverage" },
		{ "<leader>xC", "<cmd>XcodebuildShowCodeCoverageReport<cr>", desc = "Show Code Coverage Report" },
		{ "<leader>xe", "<cmd>XcodebuildTestExplorerToggle<cr>", desc = "Toggle Test Explorer" },
		{ "<leader>xs", "<cmd>XcodebuildFailingSnapshots<cr>", desc = "Show Failing Snapshots" },
		{ "<leader>xp", "<cmd>XcodebuildPreviewGenerateAndShow<cr>", desc = "Generate Preview" },
		{ "<leader>x<cr>", "<cmd>XcodebuildPreviewToggle<cr>", desc = "Toggle Preview" },
		{ "<leader>xd", "<cmd>XcodebuildSelectDevice<cr>", desc = "Select Device" },
		{ "<leader>xq", "<cmd>Telescope quickfix<cr>", desc = "Show QuickFix List" },
		{ "<leader>xa", "<cmd>XcodebuildCodeActions<cr>", desc = "Show Code Actions" },
	},
	config = function()
		require("util.ios_project").setup()

		require("xcodebuild").setup({
			restore_on_start = true,
			show_build_progress_bar = false,
			prepare_snapshot_test_previews = true,
			project_config = {
				store_in_project_dir = true,
				search_in_parent_dirs = true,
				reload_on_cwd_change = true,
			},
			commands = {
				extra_build_args = xcodebuild_incremental_args(),
				extra_test_args = xcodebuild_incremental_args(),
				keep_device_cache = true,
			},
			project_manager = {
				guess_target = true,
				should_update_project = function(path)
					return not is_swift_package_path(path)
				end,
			},
			logs = {
				auto_open_on_failed_build = true,
				live_logs = true,
				show_warnings = true,
				notify = function(message, severity)
					local ok, fidget = pcall(require, "fidget")
					if not ok then
						vim.notify(message, severity)
						return
					end

					if progress_handle then
						progress_handle.message = message
						if not message:find("Loading") then
							progress_handle:finish()
							progress_handle = nil
							if vim.trim(message) ~= "" then
								fidget.notify(message, severity)
							end
						end
					else
						fidget.notify(message, severity)
					end
				end,
				notify_progress = function(message)
					local ok, progress = pcall(require, "fidget.progress")
					if not ok then
						vim.cmd("echo " .. vim.fn.string(message))
						return
					end

					if progress_handle then
						progress_handle.title = ""
						progress_handle.message = message
					else
						progress_handle = progress.handle.create({
							message = message,
							lsp_client = { name = "xcodebuild.nvim" },
						})
					end
				end,
			},
			integrations = {
				xcodebuild_offline = {
					enabled = xcodebuild_offline_enabled(),
				},
				pymobiledevice = {
					enabled = true,
					remote_debugger_port = 65123,
				},
				xcode_build_server = {
					enabled = true,
					guess_scheme = false,
				},
				neo_tree = { enabled = true },
				telescope_nvim = { enabled = true },
				snacks_nvim = { enabled = true },
			},
		})
	end,
}
