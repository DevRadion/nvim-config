return {
	"nvim-treesitter/nvim-treesitter",
	event = { "BufReadPre", "BufNewFile" },
	build = ":TSUpdate",
	config = function()
		local parser_install_dir = vim.fn.stdpath("data") .. "/treesitter"
		vim.fn.mkdir(parser_install_dir, "p")
		vim.opt.runtimepath:append(parser_install_dir)

		local treesitter = require("nvim-treesitter.configs")

		-- Neovim 0.12 passes query captures as lists of nodes. nvim-treesitter's
		-- markdown injection directive still expects a single node, which makes
		-- Markdown buffers fail while resolving fenced-code languages.
		local function first_node(capture)
			if type(capture) == "table" then
				return capture[1]
			end
			return capture
		end

		local language_aliases = {
			ex = "elixir",
			pl = "perl",
			sh = "bash",
			ts = "typescript",
			uxn = "uxntal",
		}

		local html_script_type_languages = {
			importmap = "json",
			module = "javascript",
			["application/ecmascript"] = "javascript",
			["text/ecmascript"] = "javascript",
		}

		vim.treesitter.query.add_directive("set-lang-from-info-string!", function(match, _, source, pred, metadata)
			local node = first_node(match[pred[2]])
			if not node then
				return
			end

			local language = vim.treesitter.get_node_text(node, source):lower()
			metadata["injection.language"] = vim.filetype.match({ filename = "a." .. language })
				or language_aliases[language]
				or language
		end, { force = true, all = false })

		vim.treesitter.query.add_directive("set-lang-from-mimetype!", function(match, _, source, pred, metadata)
			local node = first_node(match[pred[2]])
			if not node then
				return
			end

			local mime_type = vim.treesitter.get_node_text(node, source)
			local parts = vim.split(mime_type, "/", {})
			metadata["injection.language"] = html_script_type_languages[mime_type] or parts[#parts]
		end, { force = true, all = false })

		-- No dedicated ObjC grammar exists; reuse C parser for syntax highlighting
		vim.treesitter.language.register("c", { "objc", "objcpp" })

		treesitter.setup({
			parser_install_dir = parser_install_dir,
			highlight = {
				enable = true,
			},
			indent = { enable = true },
			ensure_installed = {
				"json",
				"javascript",
				"typescript",
				"tsx",
				"yaml",
				"html",
				"css",
				"prisma",
				"markdown",
				"markdown_inline",
				"svelte",
				"graphql",
				"bash",
				"lua",
				"vim",
				"dockerfile",
				"gitignore",
				"query",
				"vimdoc",
				"c",
				"cpp",
				"rust",
				"go",
				"gomod",
				"gowork",
			},
			incremental_selection = {
				enable = true,
				keymaps = {
					init_selection = "<C-space>",
					node_incremental = "<C-space>",
					scope_incremental = false,
					node_decremental = "<bs>",
				},
			},
		})
	end,
}
