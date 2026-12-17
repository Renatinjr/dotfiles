-- Theme module contract (see config/theme/init.lua for the registry):
--   M.palette(variant)  -> consumer palette table (bg, bg_sec, bg_notify, text,
--                          text_sec, inlay_hint_*, fzf.setup_colors, alpha,
--                          nvim_tree, incline, bufferline, tags; optional indent, blink).
--                          Returns {} if the plugin it reads from is not loaded.
--   M.background()      -> "dark" | "light" (only when it depends on runtime state)
--   M.spec              -> the lazy.nvim spec for the colorscheme plugin
-- Only `themes.lib` may be required at the top level of a theme file.
--
-- Sora (Aejkatappaja/sora): one dark scheme. Colors are read straight off the
-- plugin's `sora.palette`, so they follow upstream instead of a transcription.
local lib = require("themes.lib")

local M = {}

function M.palette()
	local ok, sora_palette = pcall(require, "sora.palette")
	if not ok or type(sora_palette.colors) ~= "table" then
		return {}
	end
	local c = sora_palette.colors

	return {
		bg = c.bg,
		bg_sec = c.bg_float,
		bg_notify = c.bg_float,
		text = c.fg,
		text_sec = c.fg_comment,
		inlay_hint_bg = c.bg_elevated,
		inlay_hint_fg = c.fg_comment,

		fzf = {
			setup_colors = function()
				local highlights = {
					FzfLuaNormal = { bg = c.bg_float, fg = c.fg },
					FzfLuaBorder = { fg = c.border, bg = c.bg_float },
					FzfLuaCursorLine = { bg = c.bg_selection, fg = c.fg_bright },
					FzfLuaTitle = { fg = c.accent, bold = true },
					FzfLuaPrompt = { fg = c.purple, bold = true },
					FzfLuaPointer = { fg = c.cyan, bold = true },
					FzfLuaMarker = { fg = c.sage },
					FzfLuaSpinner = { fg = c.purple, bold = true },
					FzfLuaHeader = { fg = c.fg_comment },
					FzfLuaPreviewTitle = { fg = c.purple, bold = true },
				}

				for group, opts in pairs(highlights) do
					vim.api.nvim_set_hl(0, group, opts)
				end

				return {
					normal = "FzfLuaNormal",
					border = "FzfLuaBorder",
					cursor = "FzfLuaPointer",
					cursorline = "FzfLuaCursorLine",
					title = "FzfLuaTitle",
					prompt = "FzfLuaPrompt",
					pointer = "FzfLuaPointer",
					marker = "FzfLuaMarker",
					spinner = "FzfLuaSpinner",
					header = "FzfLuaHeader",
					preview_title = "FzfLuaPreviewTitle",
					help_normal = "FzfLuaNormal",
					help_border = "FzfLuaBorder",
				}
			end,
		},

		-- Sora paints every tag teal; split builtin vs component so JSX reads.
		tags = {
			builtin = c.teal,
			component = c.peach,
			attribute = c.purple,
			delimiter = c.steel,
		},

		alpha = {
			heading = c.cyan,
			button = c.purple,
			shortcut = c.gold,
		},

		indent = {
			line = c.guide,
			scope = c.guide_active,
		},

		blink = {
			fg = c.fg,
			blue = c.cyan,
			info = c.info,
			gold = c.gold,
			green = c.sage,
			red = c.rose,
			cyan = c.teal,
			pink = c.purple,
			orange = c.peach,
			comment = c.fg_comment,
			dim = c.fg_gutter,
			line = c.bg_selection,
			func = c.func,
			string = c.string,
		},

		nvim_tree = lib.make_nvim_tree({
			bg = c.bg_float,
			fg = c.fg,
			comment = c.fg_comment,
			border = c.separator,
			sel_bg = c.bg_selection,
			accent = c.cyan,
			folder = c.cyan,
			special = c.gold,
			symlink = c.teal,
			modified = c.gold,
			git_new = c.git_add,
			git_dirty = c.git_change,
			git_staged = c.sage,
			git_renamed = c.purple,
			git_deleted = c.git_delete,
			git_merge = c.rose,
		}),

		incline = {
			normal = { bg = c.bg_selection, fg = c.fg },
			border = { bg = c.bg, fg = c.bg },
			normal_nc = { bg = c.bg_elevated, fg = c.fg_comment },
			focused = { one = c.bg_selection, two = c.bg_selection },
			file_name = { guifg = c.fg },
			modified = { guifg = c.gold },
		},

		bufferline = {
			fill = { fg = c.bg_float, bg = c.bg_float },
			background = { fg = c.fg_comment, bg = c.bg_float },
			tab = { fg = c.fg_comment, bg = c.bg_float },
			tab_selected = { fg = c.fg, bg = c.bg, bold = true },
			tab_close = { fg = c.fg_comment, bg = c.bg_float },
			close_button = { fg = c.error, bg = c.bg_float },
			close_button_visible = { fg = c.error, bg = c.bg_float },
			close_button_selected = { fg = c.error, bg = c.bg },
			buffer_visible = { fg = c.fg_dim, bg = c.bg_float },
			buffer_selected = { fg = c.fg_bright, bg = c.bg, bold = true, italic = false },
			numbers = { fg = c.cyan, bg = c.bg_float },
			numbers_visible = { fg = c.cyan, bg = c.bg_float },
			numbers_selected = { fg = c.cyan, bg = c.bg, bold = true, italic = false },
			diagnostic = { fg = c.fg_comment, bg = c.bg_float },
			diagnostic_visible = { fg = c.fg_comment, bg = c.bg_float },
			diagnostic_selected = { fg = c.fg, bg = c.bg, bold = true, italic = false },
			hint = { fg = c.hint, bg = c.bg_float },
			hint_visible = { fg = c.hint, bg = c.bg_float },
			hint_selected = { fg = c.hint, bg = c.bg, bold = true, italic = false },
			hint_diagnostic = { fg = c.hint, bg = c.bg_float },
			hint_diagnostic_visible = { fg = c.hint, bg = c.bg_float },
			hint_diagnostic_selected = { fg = c.hint, bg = c.bg, bold = true, italic = false },
			info = { fg = c.info, bg = c.bg_float },
			info_visible = { fg = c.info, bg = c.bg_float },
			info_selected = { fg = c.info, bg = c.bg, bold = true, italic = false },
			info_diagnostic = { fg = c.info, bg = c.bg_float },
			info_diagnostic_visible = { fg = c.info, bg = c.bg_float },
			info_diagnostic_selected = { fg = c.info, bg = c.bg, bold = true, italic = false },
			warning = { fg = c.warning, bg = c.bg_float },
			warning_visible = { fg = c.warning, bg = c.bg_float },
			warning_selected = { fg = c.warning, bg = c.bg, bold = true, italic = false },
			warning_diagnostic = { fg = c.warning, bg = c.bg_float },
			warning_diagnostic_visible = { fg = c.warning, bg = c.bg_float },
			warning_diagnostic_selected = { fg = c.warning, bg = c.bg, bold = true, italic = false },
			error = { fg = c.error, bg = c.bg_float },
			error_visible = { fg = c.error, bg = c.bg_float },
			error_selected = { fg = c.error, bg = c.bg, bold = true, italic = false },
			error_diagnostic = { fg = c.error, bg = c.bg_float },
			error_diagnostic_visible = { fg = c.error, bg = c.bg_float },
			error_diagnostic_selected = { fg = c.error, bg = c.bg, bold = true, italic = false },
			modified = { fg = c.gold, bg = c.bg_float },
			modified_visible = { fg = c.gold, bg = c.bg_float },
			modified_selected = { fg = c.gold, bg = c.bg },
			duplicate = { fg = c.fg_comment, bg = c.bg_float, italic = true },
			duplicate_visible = { fg = c.fg_comment, bg = c.bg_float, italic = true },
			duplicate_selected = { fg = c.fg, bg = c.bg, italic = false },
			separator = { fg = c.bg_float, bg = c.bg_float },
			separator_visible = { fg = c.bg_float, bg = c.bg_float },
			separator_selected = { fg = c.bg_float, bg = c.bg },
			indicator_selected = { fg = c.cyan, bg = c.bg },
			pick_selected = { fg = c.gold, bg = c.bg, bold = true, italic = false },
			pick_visible = { fg = c.gold, bg = c.bg_float, bold = true, italic = false },
			pick = { fg = c.gold, bg = c.bg_float, bold = true, italic = false },
		},
	}
end

-- Sora (available via :colorscheme sora). setup() only stores options; the
-- switcher's :colorscheme does the loading.
M.spec = {
	"Aejkatappaja/sora",
	lazy = true,
	priority = 1000,
	opts = {
		transparent = false,
		italic = true,
		italic_comments = true,
	},
}

return M
