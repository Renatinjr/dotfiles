-- Wrapper around aquarium-vim's single `aquarium` scheme: picks the "light" style
-- and reports itself as aquarium-light, so config.theme can tell the variants
-- apart (see lua/themes/aquarium.lua). Sourced with :runtime rather than
-- :colorscheme, which Neovim silently ignores when nested inside another.
vim.g.aquarium_style = "light"
vim.cmd.runtime("colors/aquarium.vim")
vim.g.colors_name = "aquarium-light"
