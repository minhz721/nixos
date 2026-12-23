local group = vim.api.nvim_create_augroup("UserAutocmds", {
  clear = true,
})

-- Big files (> 1 MB): turn off the features that cost the most when opening.
-- Runs before FileType, so the Treesitter callback below can see the flag.
local BIGFILE_SIZE = 1024 * 1024

vim.api.nvim_create_autocmd("BufReadPre", {
  group = group,
  callback = function(ev)
    local stat = vim.uv.fs_stat(ev.match)
    if stat and stat.size > BIGFILE_SIZE then
      vim.b[ev.buf].bigfile = true
      vim.opt_local.foldmethod = "manual"
      vim.opt_local.undofile = false
      vim.opt_local.swapfile = false
      vim.opt_local.list = false
      vim.opt_local.wrap = false
    end
  end,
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

-- Enable Treesitter highlighting asynchronously when a parser is available.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(args)
    local buf = args.buf

    -- Big files stay on the plain syntax path (see BufReadPre above).
    if vim.b[buf].bigfile then
      return
    end

    local buftype = vim.bo[buf].buftype
    if buftype ~= "" and buftype ~= "help" then
      return
    end

    -- Only filetypes that have a Treesitter parser lose the legacy regex syntax;
    -- the others (fish, make, conf...) keep it. Looking for the parser file is cheap.
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if not (lang and #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) > 0) then
      return
    end

    -- Disable legacy regex syntax immediately and defer loading the Treesitter
    -- C parser (.so) to the next event loop tick so buffer opening stays instant.
    vim.bo[buf].syntax = ""
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(buf) then
        pcall(vim.treesitter.start, buf)
      end
    end)
  end,
})

-- Close help and ui3 pager windows with q.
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

-- Filetypes that manage the cursor line of their own windows (nvim-tree highlights the selected
-- row with it; mini.files is a float), which the function below would otherwise switch off.
local own_cursorline = { NvimTree = true, minifiles = true }

-- Show cursorline only in the active normal, non-floating window.
local function update_cursorline()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local win_config = vim.api.nvim_win_get_config(win)

  if own_cursorline[vim.bo[buf].filetype] then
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
    if not own_cursorline[vim.bo.filetype] then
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
