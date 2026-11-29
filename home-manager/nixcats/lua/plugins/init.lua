-- Core UI plugins loaded immediately (which-key loads at VeryLazy)
require("plugins.snacks")
require("plugins.mini")

-- Key-triggered lazy tools (loaded on first keypress)
require("plugins.undo-tree")

-- 1. VeryLazy: Load non-critical UI helpers after UI is settled
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "which-key.nvim")

    local ok, err = pcall(require, "plugins.which-key")
    if not ok then
      vim.notify(("Failed to load plugins.which-key:\n%s"):format(err), vim.log.levels.WARN)
    end
  end,
})

vim.api.nvim_create_autocmd("UIEnter", {
  once = true,
  callback = function()
    vim.defer_fn(function()
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
    end, 50)
  end,
})

-- 2. BufReadPre / BufNewFile: Load general editing, git, LSP, formatters, and linters on file open
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  once = true,
  callback = function()
    local file_plugins = {
      "gitsigns.nvim",
      "nvim-lspconfig",
      "conform.nvim",
      "nvim-lint",
      "nvim-ts-autotag",
      "ts-comments-nvim",
      "todo-comments.nvim",
      "rainbow-delimiters.nvim",
      "nvim-treesitter-textobjects",
    }
    for _, p in ipairs(file_plugins) do
      pcall(vim.cmd.packadd, p)
    end

    require("lsp")
    require("linter")
    require("plugins.gitsigns")
    require("plugins.conform")
    require("plugins.editing")
  end,
})

-- 3. InsertEnter: Load completion engine on entering insert mode
vim.api.nvim_create_autocmd("InsertEnter", {
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "blink.cmp")
    pcall(vim.cmd.packadd, "friendly-snippets")

    require("plugins.blink-cmp")
  end,
})

-- 4. FileType: Load language-specific plugins only when needed
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown" },
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "render-markdown.nvim")
    require("plugins.render-markdown")
  end,
})

require("plugins.rust")
