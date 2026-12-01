local group = vim.api.nvim_create_augroup("UserAutocmds", {
  clear = true,
})

-- Highlight yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    if vim.hl and vim.hl.on_yank then
      vim.hl.on_yank()
    elseif vim.highlight and vim.highlight.on_yank then
      vim.highlight.on_yank()
    end
  end,
})

-- Enable Treesitter highlighting when a parser is available.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})

-- Close help and ui2 pager windows with q.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "help", "pager" },
  callback = function(args)
    vim.keymap.set("n", "q", "<cmd>close<CR>", {
      buffer = args.buf,
      silent = true,
      desc = "Close window",
    })
  end,
})

-- Avoid continuing comments on a new line.
vim.api.nvim_create_autocmd("BufEnter", {
  group = group,
  callback = function(args)
    vim.bo[args.buf].formatoptions = vim.bo[args.buf].formatoptions:gsub("[cro]", "")
  end,
})

local function set_indent(width, expandtab)
  vim.opt_local.expandtab = expandtab
  vim.opt_local.tabstop = width
  vim.opt_local.shiftwidth = width
  vim.opt_local.softtabstop = width
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "html",
    "css",
    "json",
    "jsonc",
    "sh",
    "bash",
  },
  callback = function()
    set_indent(4, false)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "rust", "python", "kdl" },
  callback = function()
    set_indent(4, true)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "nix", "yaml", "toml", "lua" },
  callback = function()
    set_indent(2, true)
  end,
})

-- Show cursorline only in the active window (skip special/floating buffers)
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
  group = group,
  callback = function(args)
    if vim.bo[args.buf].buftype == "" then
      vim.wo.cursorline = true
    end
  end,
})
vim.api.nvim_create_autocmd("WinLeave", {
  group = group,
  callback = function()
    vim.wo.cursorline = false
  end,
})
