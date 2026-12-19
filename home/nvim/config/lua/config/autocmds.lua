-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

local diff = require("config.luna").diff

local function set_diff_colours()
  vim.api.nvim_set_hl(0, "DiffChange", { bg = diff.change, reverse = false })
  vim.api.nvim_set_hl(0, "DiffAdd", { bg = diff.add, reverse = false })
  vim.api.nvim_set_hl(0, "DiffDelete", { bg = diff.delete, reverse = false })
  vim.api.nvim_set_hl(0, "DiffviewAddAsDelete", { bg = diff.delete, reverse = false })
  vim.api.nvim_set_hl(0, "DiffText", { bg = diff.text, reverse = false })
  vim.api.nvim_set_hl(0, "DiffviewDiffDeleteDim", { fg = diff.dim, reverse = false })
end

set_diff_colours()
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "luna",
  callback = set_diff_colours,
})
