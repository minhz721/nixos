-- fzf-lua: loaded on first use (a keymap, or the first vim.ui.select such as code actions).
local map = vim.keymap.set
local M = {}

local loaded = false
local failed = false
local original_select = vim.ui.select

local function load()
  if loaded then
    return true
  end
  if failed then
    return false
  end
  pcall(vim.cmd.packadd, "fzf-lua")
  local ok, fzf = pcall(require, "fzf-lua")
  if not ok then
    failed = true
    vim.ui.select = original_select
    vim.notify("fzf-lua is not installed", vim.log.levels.WARN)
    return false
  end
  loaded = true
  fzf.setup({
    winopts = {
      height = 0.85,
      width = 0.80,
      border = "rounded",
      preview = { scrollbar = false },
    },
    previewers = {
      builtin = {
        syntax = true,
        -- Skip syntax highlighting / loading for big files in the preview.
        syntax_limit_b = 1024 * 256,
        limit_b = 1024 * 1024 * 2,
      },
    },
    -- Don't run `git status` just to decorate every entry.
    files = { git_icons = false },
    grep = { git_icons = false },
    -- Also list files opened in the current session (shada is only written on exit).
    oldfiles = { include_current_session = true },
  })

  -- Compact vim.ui.select (code actions etc.): height follows the number of items.
  fzf.register_ui_select(function(_, items)
    local min_h, max_h = 0.15, 0.70
    local h = (#items + 4) / vim.o.lines
    h = math.max(min_h, math.min(max_h, h))
    return { winopts = { height = h, width = 0.60, row = 0.40 } }
  end)
  return true
end

function M.run(name, opts)
  if not load() then
    return false
  end
  local fzf = require("fzf-lua")
  if type(fzf[name]) ~= "function" then
    vim.notify("fzf-lua has no picker called " .. name, vim.log.levels.WARN)
    return false
  end
  fzf[name](opts)
  return true
end

local custom_select
custom_select = function(...)
  if load() and vim.ui.select ~= custom_select then
    return vim.ui.select(...)
  end
  return original_select(...)
end
vim.ui.select = custom_select

local function fzf(name, opts)
  return function()
    M.run(name, opts)
  end
end

-- Find
map("n", "<leader><space>", fzf("files"), { desc = "Find files" })
map("n", "<leader>ff", fzf("files"), { desc = "Find files" })
map("n", "<leader>fg", fzf("live_grep"), { desc = "Search project" })
map("n", "<leader>fc", fzf("grep_curbuf"), { desc = "Search current file" })
map("n", "<leader>fb", fzf("buffers"), { desc = "Find buffers" })
map("n", "<leader>fh", fzf("helptags"), { desc = "Search help tags" })
map("n", "<leader>fr", fzf("oldfiles"), { desc = "Recent files" })
map("n", "<leader>fw", fzf("grep_cword"), { desc = "Search current word" })
map("x", "<leader>fw", fzf("grep_visual"), { desc = "Search selection" })
map("n", "<leader>fk", fzf("keymaps"), { desc = "Search keymaps" })
map("n", "<leader>fC", fzf("commands"), { desc = "Commands" })
map("n", "<leader>fR", fzf("resume"), { desc = "Resume last search" })

-- LSP / diagnostics
map("n", "<leader>fs", fzf("lsp_document_symbols"), { desc = "Document symbols" })
map("n", "<leader>fS", fzf("lsp_live_workspace_symbols"), { desc = "Workspace symbols" })
map("n", "<leader>fd", fzf("diagnostics_document"), { desc = "Document diagnostics" })
map("n", "<leader>fD", fzf("diagnostics_workspace"), { desc = "Workspace diagnostics" })

return M
