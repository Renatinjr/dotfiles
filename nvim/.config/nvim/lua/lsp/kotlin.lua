-- Kotlin language server: JetBrains' kotlin-lsp, the IntelliJ engine run headless
-- (Mason package "kotlin-lsp", binary `intellij-server`, config name "kotlin_lsp").
--
-- Plain module rather than a lazy spec, like lsp/eslint.lua: there is no plugin
-- behind it. plugins/lsp/lspconfig.lua calls M.setup() and enables the server;
-- nvim-lspconfig's lsp/kotlin_lsp.lua supplies `filetypes`, and capabilities come
-- from the vim.lsp.config("*", ...) block there.

local M = {}

local APPLY_COMPLETION = "jetbrains.kotlin.completion.apply"

-- Per-project server state (indexes, logs). One directory per root, because two
-- servers cannot share a system path. The hash separates same-named projects.
local function system_path(root)
	local dir = vim.fn.fnamemodify(root, ":p")
	local name = vim.fn.fnamemodify(root, ":p:h:t")
	return vim.fs.joinpath(vim.env.HOME, ".cache/kotlin-lsp-workspaces", name .. "-" .. vim.fn.sha256(dir):sub(1, 8))
end

-- The server runs on its own bundled JBR; this JDK is what your *code* is
-- analyzed against. Asked from inside the project so per-project pins win.
local function detect_jdk(root)
	if vim.env.JAVA_HOME and vim.env.JAVA_HOME ~= "" then
		return vim.env.JAVA_HOME
	end
	for _, manager in ipairs({ "mise", "asdf" }) do
		if vim.fn.executable(manager) == 1 then
			local out = vim.system({ manager, "where", "java" }, { cwd = root, text = true }):wait(5000)
			local home = vim.trim(out.stdout or "")
			if out.code == 0 and vim.uv.fs_stat(home .. "/bin/java") then
				return home
			end
		end
	end
end

local function start_server(dispatchers, config)
	local root = config.root_dir or vim.fn.getcwd()
	local dir = system_path(root)
	vim.fn.mkdir(dir, "p")
	return vim.lsp.rpc.start({ "intellij-server", "--stdio", "--system-path=" .. dir }, dispatchers, {
		cwd = root,
		-- IntelliJ's indexer is memory-hungry on large Gradle projects.
		env = { IJ_JAVA_OPTIONS = vim.trim((vim.env.IJ_JAVA_OPTIONS or "") .. " -Xmx1536m") },
	})
end

-- Completion workaround. Items arrive with an empty textEdit plus a command that
-- makes the server insert the text, imports and brackets. VS Code inserts nothing
-- and runs the command; Neovim frontends insert the label first, so the server's
-- edit lands on top of it. Replace each item's edit with one that rewrites the
-- typed prefix to itself, leaving the buffer as the server expects it.
--
-- Frontends pass their own callback to client:request, bypassing `handlers`, so
-- wrapping the method is the only hook that covers them.
local function wrap_completion(client)
	local request = client.request
	local noop -- edit for the latest completion list; resolve re-sends the empty one

	local function patch(item)
		if noop and type(item.command) == "table" and item.command.command == APPLY_COMPLETION then
			item.textEdit = vim.deepcopy(noop)
			item.insertTextFormat = vim.lsp.protocol.InsertTextFormat.PlainText
		end
	end

	client.request = function(self, method, params, handler, bufnr)
		local inner = handler
		if inner and method == "textDocument/completion" then
			local pos = params.position
			local buf = vim.uri_to_bufnr(params.textDocument.uri)
			local line = vim.api.nvim_buf_get_lines(buf, pos.line, pos.line + 1, false)[1] or ""
			local col = vim.str_byteindex(line, client.offset_encoding, pos.character, false)
			local prefix = line:sub(1, col):match("[%w_$]*$")
			local edit = {
				range = {
					start = { line = pos.line, character = pos.character - #prefix },
					["end"] = { line = pos.line, character = pos.character },
				},
				newText = prefix,
			}
			handler = function(err, result, ...)
				if result then
					noop = edit
					vim.iter(result.items or result):each(patch)
				end
				return inner(err, result, ...)
			end
		elseif inner and method == "completionItem/resolve" then
			handler = function(err, result, ...)
				if result then
					patch(result)
				end
				return inner(err, result, ...)
			end
		end
		return request(self, method, params, handler, bufnr)
	end
end

local handlers = {
	-- Second half of the completion workaround: the server places the caret with
	-- showDocument. Move it directly when the buffer is already current, since the
	-- default handler may switch windows and scroll.
	["window/showDocument"] = function(err, params, ctx)
		local buf = vim.api.nvim_get_current_buf()
		if params.selection and not params.external and vim.uri_from_bufnr(buf) == params.uri then
			local client = assert(vim.lsp.get_client_by_id(ctx.client_id))
			local pos = params.selection.start
			local line = vim.api.nvim_buf_get_lines(buf, pos.line, pos.line + 1, false)[1] or ""
			local col = vim.str_byteindex(line, client.offset_encoding, pos.character, false)
			local ok = pcall(vim.api.nvim_win_set_cursor, 0, { pos.line + 1, col })
			return { success = ok }
		end
		return vim.lsp.handlers["window/showDocument"](err, params, ctx)
	end,

	-- The server stamps edits with its own change counter instead of the version
	-- Neovim sent, so after the first change every refactoring edit looks stale and
	-- is dropped. Clear the version so it applies to the current buffer.
	["workspace/applyEdit"] = function(err, params, ctx)
		for _, change in ipairs(params.edit.documentChanges or {}) do
			if change.textDocument then
				change.textDocument.version = vim.NIL
			end
		end
		return vim.lsp.handlers["workspace/applyEdit"](err, params, ctx)
	end,
}

local function set_keymaps(client, bufnr)
	local function organize_imports()
		client:exec_cmd({
			title = "Organize imports",
			command = "kotlin.organize.imports",
			arguments = { vim.uri_from_bufnr(bufnr) },
		}, { bufnr = bufnr })
	end

	local function show_log()
		local log = system_path(client.root_dir or vim.fn.getcwd()) .. "/system/log/intellij-server.log"
		if vim.uv.fs_stat(log) then
			vim.cmd.split(vim.fn.fnameescape(log))
			vim.cmd("normal! G")
		else
			vim.notify("No kotlin-lsp log at " .. log, vim.log.levels.WARN)
		end
	end

	-- `<leader>k` is globally the fzf-lua keymaps picker (plugins/editor/fzf.lua);
	-- these buffer-local maps shadow it inside Kotlin buffers only.
	--
	-- Set with vim.keymap.set rather than which-key's `add()`: which-key only drains
	-- its spec queue once, from its own setup(), so an `add()` issued later -- e.g.
	-- on attach -- is queued and silently never applied. The group label below still
	-- goes through which-key, via the module that setup() itself calls.
	local keys = {
		{ "a", vim.lsp.buf.code_action, "code actions" },
		{
			"q",
			function()
				vim.lsp.buf.code_action({ context = { only = { "quickfix" } } })
			end,
			"quick fix",
		},
		{ "o", organize_imports, "organize imports" },
		{
			"f",
			function()
				vim.lsp.buf.format({ name = "kotlin_lsp" })
			end,
			"format (IntelliJ rules)",
		},
		{ "s", "<cmd>FzfLua lsp_document_symbols<CR>", "document symbols" },
		{ "S", "<cmd>FzfLua lsp_live_workspace_symbols<CR>", "workspace symbols" },
		{ "r", vim.lsp.buf.references, "references" },
		{ "n", vim.lsp.buf.rename, "rename symbol" },
		{ "t", vim.lsp.buf.type_definition, "type definition" },
		{ "i", vim.lsp.buf.implementation, "implementation" },
		{ "c", vim.lsp.buf.incoming_calls, "incoming calls" },
		{ "C", vim.lsp.buf.outgoing_calls, "outgoing calls" },
		{
			"h",
			function()
				local filter = { bufnr = bufnr }
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
			end,
			"toggle inlay hints",
		},
		{ "l", show_log, "show server log" },
	}
	for _, key in ipairs(keys) do
		vim.keymap.set("n", "<leader>k" .. key[1], key[2], { buffer = bufnr, silent = true, desc = key[3] })
	end

	pcall(function()
		require("which-key.config").add({ { "<leader>k", group = "Kotlin", buffer = bufnr } })
	end)
end

function M.setup()
	vim.lsp.config("kotlin_lsp", {
		cmd = start_server,

		-- Priority-grouped: the first group wins outright, so a multi-module build
		-- roots on the workspace dir rather than the nearest module's build file.
		root_markers = {
			{ "settings.gradle", "settings.gradle.kts", "mvnw", "mvnw.cmd", ".git" },
			{ "build.gradle", "build.gradle.kts", "pom.xml" },
		},

		-- The keys under `hints` are the server's option ids, dots included. Only
		-- those present and true are rendered.
		settings = {
			jetbrains = {
				kotlin = {
					hints = {
						["parameters"] = true, -- parameter names at call sites
						["parameters.compiled"] = true, -- same, for compiled/external functions
						["parameters.excluded"] = false, -- parameters IntelliJ excludes by default
						["parameters.context"] = false, -- context parameters
						["type.property"] = true, -- inferred property types
						["type.variable"] = true, -- inferred local variable types
						["type.function.return"] = true, -- inferred return types
						["type.function.parameter"] = true, -- function parameter types
						["lambda.return"] = true,
						["lambda.receivers.parameters"] = true,
						["value.ranges"] = true,
						["value.kotlin.time"] = true, -- kotlin.time unit warnings
						["call.chains"] = false, -- intermediate types in chains (noisy)
					},
				},
			},
		},

		handlers = handlers,

		-- Both values depend on the project root, which is only known here.
		before_init = function(params, config)
			local options = { defaultSdk = detect_jdk(config.root_dir) }
			if config.root_dir then
				-- Everything JVM here is Gradle, so skip the build-system probe.
				options.buildTools = { [vim.uri_from_fname(config.root_dir)] = "gradle" }
			end
			params.initializationOptions = next(options) and options or vim.empty_dict()
		end,

		on_init = wrap_completion,

		on_attach = function(client, bufnr)
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })

			-- Prefer the server's folds over treesitter's, in windows showing this buffer.
			if client:supports_method("textDocument/foldingRange") then
				for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
					vim.wo[win][0].foldmethod = "expr"
					vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
					vim.wo[win][0].foldlevel = 99
				end
			end

			set_keymaps(client, bufnr)
		end,
	})
end

return M
