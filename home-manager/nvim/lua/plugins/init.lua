-- Core UI & editing (loaded immediately at startup)
require("plugins.mini")
require("plugins.mini-edit")
require("plugins.multicursor")

-- Key-triggered lazy tools (loaded on first keypress)
require("plugins.undo-tree")
require("plugins.grug-far")
require("plugins.fff")
require("plugins.nvim-tree")

-- Language-specific lazy tools
require("plugins.rust")

-- Event-based lazy loading via Neovim's built-in :packadd
local group = vim.api.nvim_create_augroup("LazyPlugins", { clear = true })

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "VeryLazy",
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "which-key.nvim")
    require("plugins.which-key")
  end,
})

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  group = group,
  once = true,
  callback = function()
    for _, name in ipairs({
      "conform.nvim",
      "nvim-ts-autotag",
      "rainbow-delimiters.nvim",
    }) do
      pcall(vim.cmd.packadd, name)
    end
    require("plugins.conform")
    require("plugins.editing")
  end,
})

-- blink.cmp must be loaded before the LSP servers start, so they get its capabilities.
local blink_loaded = false
local function load_blink()
  if blink_loaded then
    return
  end
  blink_loaded = true
  pcall(vim.cmd.packadd, "friendly-snippets")
  pcall(vim.cmd.packadd, "blink.cmp")
  require("plugins.blink-cmp")
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "InsertEnter" }, {
  group = group,
  callback = load_blink,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "render-markdown.nvim")
    require("plugins.render-markdown")
  end,
})

-- Fire VeryLazy after initial UI render
vim.api.nvim_create_autocmd("UIEnter", {
  group = group,
  once = true,
  callback = function()
    vim.schedule(function()
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
    end)
  end,
})
