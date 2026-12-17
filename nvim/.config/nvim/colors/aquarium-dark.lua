-- Wrapper around aquarium-vim's single `aquarium` scheme: picks the "dark" style
-- and reports itself as aquarium-dark, so config.theme can tell the variants
-- apart (see lua/themes/aquarium.lua). Sourced with :runtime rather than
-- :colorscheme, which Neovim silently ignores when nested inside another.
vim.g.aquarium_style = "dark"
vim.cmd.runtime("colors/aquarium.vim")
vim.g.colors_name = "aquarium-dark"
