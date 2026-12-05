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
    local buf = args.buf
    local buftype = vim.bo[buf].buftype
    if buftype ~= "" and buftype ~= "help" then
      return
    end

    local path = vim.api.nvim_buf_get_name(buf)
    if path ~= "" then
      local stat = vim.uv.fs_stat(path)
      -- Skip parser/highlighter startup for files larger than 1 MiB.
      if stat and stat.size > 1024 * 1024 then
        return
      end
    end

    pcall(vim.treesitter.start, buf)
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

-- Treat hyphens as part of a word only in CSS and HTML.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "css", "html" },
  callback = function()
    vim.opt_local.iskeyword:append("-")
  end,
})

-- Show cursorline only in the active normal, non-floating window.
local function update_cursorline()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local win_config = vim.api.nvim_win_get_config(win)

  -- The mini.files explorer manages the cursor line of its own windows.
  if vim.bo[buf].filetype == "minifiles" then
    return
  end

  local normal = vim.bo[buf].buftype == ""
  vim.wo[win].cursorline = win_config.relative == "" and normal
end

vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
  group = group,
  callback = update_cursorline,
})

vim.api.nvim_create_autocmd("WinLeave", {
  group = group,
  callback = function()
    if vim.bo.filetype ~= "minifiles" then
      vim.wo.cursorline = false
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})
