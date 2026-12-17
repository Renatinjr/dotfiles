-- Theme module contract (see config/theme/init.lua for the registry):
--   M.palette(variant)  -> consumer palette table (bg, bg_sec, bg_notify, text,
--                          text_sec, inlay_hint_*, fzf.setup_colors, alpha,
--                          nvim_tree, incline, bufferline, tags; optional indent, blink).
--                          Returns {} if the plugin it reads from is not loaded.
--   M.background()      -> "dark" | "light" (only when it depends on runtime state)
--   M.spec              -> the lazy.nvim spec for the colorscheme plugin
-- Only `themes.lib` may be required at the top level of a theme file.
--
-- Aquarium (FrenzyExists/aquarium-vim) is a vimscript scheme with ONE
-- colorscheme name, `aquarium`, whose palette is picked by `g:aquarium_style`
-- ("dark" | "light" | "mish"). The registry identifies themes by colorscheme
-- name, so colors/aquarium-<style>.lua in this config wraps it: each sets the
-- style, runs `:colorscheme aquarium`, then renames vim.g.colors_name back to
-- the wrapper. The palettes below are transcribed from the plugin's
-- autoload/aquarium/colors.vim (base16 slots gui00..gui0F).
local lib = require("themes.lib")

local M = {}

M.STYLES = {
	dark = {
		gui00 = "#20202A",
		gui01 = "#2C2E3E",
		gui02 = "#A7B7D6",
		gui03 = "#44495E",
		gui04 = "#C6D0E9",
		gui05 = "#63718B",
		gui06 = "#313449",
		gui07 = "#1A1A24",
		gui08 = "#EBB9B9",
		gui09 = "#E8CCA7",
		gui0A = "#E6DFB8",
		gui0B = "#B1DBA4",
		gui0C = "#B8DEEB",
		gui0D = "#CDDBF9",
		gui0E = "#F6BBE7",
		gui0F = "#EAC1C1",
	},
	light = {
		gui00 = "#E6E6F1",
		gui01 = "#D5D4E0",
		gui02 = "#7F8E9D",
		gui03 = "#CCCBD9",
		gui04 = "#7F8E9D",
		gui05 = "#708190",
		gui06 = "#9CA6B9",
		gui07 = "#D7D7E2",
		gui08 = "#C34864",
		gui09 = "#D66652",
		gui0A = "#DE956F",
		gui0B = "#7D9685",
		gui0C = "#829FB0",
		gui0D = "#6A8CBC",
		gui0E = "#8787BF",
		gui0F = "#E06B6B",
	},
	mish = {
		gui00 = "#292B2F",
		gui01 = "#36393F",
		gui02 = "#97A1AF",
		gui03 = "#4D5664",
		gui04 = "#C8D0DA",
		gui05 = "#DCE4EE",
		gui06 = "#44484F",
		gui07 = "#1F2025",
		gui08 = "#EBB9B9",
		gui09 = "#EBD1B9",
		gui0A = "#EBE3B9",
		gui0B = "#C2EBB9",
		gui0C = "#B9DEEB",
		gui0D = "#B9CAEB",
		gui0E = "#D9B9EB",
		gui0F = "#EBB9D9",
	},
}

function M.palette(variant)
	local s = M.STYLES[variant] or M.STYLES.dark
	local p = {
		bg = s.gui00,
		bg_alt = s.gui07, -- one step darker than the editor
		surface = s.gui01, -- Pmenu / Visual
		surface2 = s.gui06,
		border = s.gui03, -- also aquarium's Comment color
		fg = s.gui04,
		fg_dim = s.gui05,
		red = s.gui08,
		orange = s.gui09,
		yellow = s.gui0A,
		green = s.gui0B,
		cyan = s.gui0C,
		blue = s.gui0D,
		magenta = s.gui0E,
		pink = s.gui0F,
	}

	return {
		bg = p.bg,
		bg_sec = p.bg_alt,
		bg_notify = p.bg_alt,
		text = p.fg,
		text_sec = p.fg_dim,
		inlay_hint_bg = p.surface,
		inlay_hint_fg = p.fg_dim,

		fzf = {
			setup_colors = function()
				local highlights = {
					FzfLuaNormal = { bg = p.bg, fg = p.fg },
					FzfLuaBorder = { fg = p.border, bg = p.bg },
					FzfLuaCursorLine = { bg = p.surface, fg = p.blue },
					FzfLuaTitle = { fg = p.cyan, bold = true },
					FzfLuaPrompt = { fg = p.magenta, bold = true },
					FzfLuaPointer = { fg = p.magenta, bold = true },
					FzfLuaMarker = { fg = p.green },
					FzfLuaSpinner = { fg = p.magenta, bold = true },
					FzfLuaHeader = { fg = p.fg_dim },
					FzfLuaPreviewTitle = { fg = p.magenta, bold = true },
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

		tags = {
			builtin = p.blue,
			component = p.yellow,
			attribute = p.magenta,
			delimiter = p.border,
		},

		alpha = {
			heading = p.cyan,
			button = p.magenta,
			shortcut = p.blue,
		},

		indent = {
			line = p.surface,
			scope = p.border,
		},

		blink = {
			fg = p.fg,
			blue = p.blue,
			info = p.cyan,
			gold = p.yellow, -- Type
			green = p.cyan, -- Function
			red = p.red,
			cyan = p.cyan,
			pink = p.magenta,
			orange = p.orange,
			comment = p.fg_dim,
			dim = p.surface2,
			line = p.surface,
			func = p.cyan,
			string = p.green,
		},

		nvim_tree = lib.make_nvim_tree({
			bg = p.bg,
			fg = p.fg,
			comment = p.fg_dim,
			border = p.border,
			sel_bg = p.surface,
			accent = p.cyan,
			folder = p.blue,
			special = p.yellow,
			symlink = p.cyan,
			modified = p.orange,
			git_new = p.green,
			git_dirty = p.yellow,
			git_staged = p.green,
			git_renamed = p.magenta,
			git_deleted = p.red,
			git_merge = p.pink,
		}),

		incline = {
			normal = { bg = p.surface, fg = p.fg },
			border = { bg = p.bg, fg = p.bg },
			normal_nc = { bg = p.bg_alt, fg = p.fg_dim },
			focused = { one = p.surface, two = p.surface },
			file_name = { guifg = p.fg },
			modified = { guifg = p.orange },
		},

		bufferline = {
			fill = { fg = p.bg_alt, bg = p.bg_alt },
			background = { fg = p.fg_dim, bg = p.bg_alt },
			tab = { fg = p.fg_dim, bg = p.bg_alt },
			tab_selected = { fg = p.fg, bg = p.bg, bold = true },
			tab_close = { fg = p.fg_dim, bg = p.bg_alt },
			close_button = { fg = p.red, bg = p.bg_alt },
			close_button_visible = { fg = p.red, bg = p.bg_alt },
			close_button_selected = { fg = p.red, bg = p.bg },
			buffer_visible = { fg = p.fg_dim, bg = p.bg_alt },
			buffer_selected = { fg = p.fg, bg = p.bg, bold = true, italic = false },
			numbers = { fg = p.cyan, bg = p.bg_alt },
			numbers_visible = { fg = p.cyan, bg = p.bg_alt },
			numbers_selected = { fg = p.cyan, bg = p.bg, bold = true, italic = false },
			diagnostic = { fg = p.fg_dim, bg = p.bg_alt },
			diagnostic_visible = { fg = p.fg_dim, bg = p.bg_alt },
			diagnostic_selected = { fg = p.fg, bg = p.bg, bold = true, italic = false },
			hint = { fg = p.magenta, bg = p.bg_alt },
			hint_visible = { fg = p.magenta, bg = p.bg_alt },
			hint_selected = { fg = p.magenta, bg = p.bg, bold = true, italic = false },
			hint_diagnostic = { fg = p.magenta, bg = p.bg_alt },
			hint_diagnostic_visible = { fg = p.magenta, bg = p.bg_alt },
			hint_diagnostic_selected = { fg = p.magenta, bg = p.bg, bold = true, italic = false },
			info = { fg = p.cyan, bg = p.bg_alt },
			info_visible = { fg = p.cyan, bg = p.bg_alt },
			info_selected = { fg = p.cyan, bg = p.bg, bold = true, italic = false },
			info_diagnostic = { fg = p.cyan, bg = p.bg_alt },
			info_diagnostic_visible = { fg = p.cyan, bg = p.bg_alt },
			info_diagnostic_selected = { fg = p.cyan, bg = p.bg, bold = true, italic = false },
			warning = { fg = p.yellow, bg = p.bg_alt },
			warning_visible = { fg = p.yellow, bg = p.bg_alt },
			warning_selected = { fg = p.yellow, bg = p.bg, bold = true, italic = false },
			warning_diagnostic = { fg = p.yellow, bg = p.bg_alt },
			warning_diagnostic_visible = { fg = p.yellow, bg = p.bg_alt },
			warning_diagnostic_selected = { fg = p.yellow, bg = p.bg, bold = true, italic = false },
			error = { fg = p.red, bg = p.bg_alt },
			error_visible = { fg = p.red, bg = p.bg_alt },
			error_selected = { fg = p.red, bg = p.bg, bold = true, italic = false },
			error_diagnostic = { fg = p.red, bg = p.bg_alt },
			error_diagnostic_visible = { fg = p.red, bg = p.bg_alt },
			error_diagnostic_selected = { fg = p.red, bg = p.bg, bold = true, italic = false },
			modified = { fg = p.orange, bg = p.bg_alt },
			modified_visible = { fg = p.orange, bg = p.bg_alt },
			modified_selected = { fg = p.orange, bg = p.bg },
			duplicate = { fg = p.fg_dim, bg = p.bg_alt, italic = true },
			duplicate_visible = { fg = p.fg_dim, bg = p.bg_alt, italic = true },
			duplicate_selected = { fg = p.fg, bg = p.bg, italic = false },
			separator = { fg = p.bg_alt, bg = p.bg_alt },
			separator_visible = { fg = p.bg_alt, bg = p.bg_alt },
			separator_selected = { fg = p.bg_alt, bg = p.bg },
			indicator_selected = { fg = p.cyan, bg = p.bg },
			pick_selected = { fg = p.orange, bg = p.bg, bold = true, italic = false },
			pick_visible = { fg = p.orange, bg = p.bg_alt, bold = true, italic = false },
			pick = { fg = p.orange, bg = p.bg_alt, bold = true, italic = false },
		},
	}
end

-- Aquarium (available via :colorscheme aquarium-dark / -light / -mish, the
-- wrappers in colors/). Options are vimscript globals, read at load time.
M.spec = {
	"FrenzyExists/aquarium-vim",
	branch = "develop",
	lazy = true,
	priority = 1000,
	init = function()
		vim.g.aqua_bold = 1
		vim.g.aqua_transparency = 0
	end,
}

return M
