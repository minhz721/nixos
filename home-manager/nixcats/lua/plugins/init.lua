-- Core UI loaded immediately: mini (icons / statusline / tabline) and snacks
require("plugins.mini")
require("plugins.snacks")

-- Key-triggered lazy tools (loaded on first keypress)
require("plugins.undo-tree")
-- 1. VeryLazy: which-key and the mini editing modules, after the UI is settled
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "which-key.nvim")

    for _, mod in ipairs({ "plugins.which-key", "plugins.mini-edit" }) do
      local ok, err = pcall(require, mod)
      if not ok then
        vim.notify(("Failed to load %s:\n%s"):format(mod, err), vim.log.levels.WARN)
      end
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
      "nvim-ts-autotag",
      "ts-comments.nvim",
      "todo-comments.nvim",
      "rainbow-delimiters.nvim",
      "nvim-treesitter-textobjects",
    }
    for _, p in ipairs(file_plugins) do
      pcall(vim.cmd.packadd, p)
    end

    require("lsp")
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
