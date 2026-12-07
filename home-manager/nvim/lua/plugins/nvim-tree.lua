-- nvim-tree is loaded the first time the explorer is opened, or at startup when
-- Neovim is launched on a directory (`nvim .`), since netrw is disabled.
local map = vim.keymap.set
local loaded = false
local failed = false

-- No cursor-word highlighting inside the tree.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "NvimTree",
  callback = function(args)
    vim.b[args.buf].minicursorword_disable = true
  end,
})

local function on_attach(bufnr)
  local api = require("nvim-tree.api")
  api.config.mappings.default_on_attach(bufnr)

  local function opts(desc)
    return {
      desc = "nvim-tree: " .. desc,
      buffer = bufnr,
      noremap = true,
      silent = true,
      nowait = true,
    }
  end
  map("n", "l", api.node.open.edit, opts("Open"))
  map("n", "h", api.node.navigate.parent_close, opts("Close directory"))
end

local function load()
  if loaded then
    return true
  end
  if failed then
    return false
  end

  pcall(vim.cmd.packadd, "nvim-tree.lua")
  local ok, tree = pcall(require, "nvim-tree")
  if not ok then
    failed = true
    vim.notify("nvim-tree.lua is not installed", vim.log.levels.WARN)
    return false
  end

  -- Plain file tree: view, create, rename, delete.
  -- No git, diagnostics or "modified" markers, and no auto-following of the buffer.
  tree.setup({
    on_attach = on_attach,
    view = { width = 32 },
    git = { enable = false },
    diagnostics = { enable = false },
    modified = { enable = false },
    renderer = {
      icons = {
        show = { git = false, modified = false, diagnostics = false, bookmarks = false },
      },
    },
    filters = {
      dotfiles = false, -- show dotfiles (`H` toggles them)
      custom = { "^\\.git$" }, -- but never the .git directory
    },
  })

  -- Quit Neovim when the tree is the last window left.
  vim.api.nvim_create_autocmd("BufEnter", {
    group = vim.api.nvim_create_augroup("UserNvimTreeQuit", { clear = true }),
    nested = true,
    callback = function()
      if #vim.api.nvim_list_wins() == 1 and vim.bo.filetype == "NvimTree" then
        vim.cmd("quit")
      end
    end,
  })

  loaded = true
  return true
end

map("n", "<leader>e", function()
  if load() then
    require("nvim-tree.api").tree.toggle({ find_file = true, focus = true })
  end
end, { desc = "Explorer" })

map("n", "<leader>E", function()
  if load() then
    require("nvim-tree.api").tree.find_file({ open = true, focus = true })
  end
end, { desc = "Explorer (reveal current file)" })

-- `nvim .` / `nvim some/dir`: nvim-tree must be set up before the directory buffer
-- is entered so that it can take over (hijack_directories).
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  load()
end
