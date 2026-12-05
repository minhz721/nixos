local map = vim.keymap.set

local ok, files = pcall(require, "mini.files")
if not ok then
  return
end

files.setup({
  options = {
    -- `nvim .` / `nvim some/dir` opens the explorer (netrw is disabled in options.lua).
    use_as_default_explorer = true,
    -- No trash, same behaviour as the old oil.nvim config.
    permanent_delete = true,
  },
  windows = {
    preview = true,
    width_focus = 30,
    width_nofocus = 20,
    width_preview = 50,
  },
  mappings = {
    close = "q",
    go_in = "l",
    go_in_plus = "<CR>", -- open the file and close the explorer
    go_out = "h",
    go_out_plus = "H",
    synchronize = "=", -- apply the edits (`:write` / <C-s> works too)
  },
})

-- Dotfiles are shown by default (oil.nvim had show_hidden = true); `g.` toggles them.
local show_dotfiles = true
local function toggle_dotfiles()
  show_dotfiles = not show_dotfiles
  files.refresh({
    content = {
      filter = show_dotfiles and function()
        return true
      end or function(entry)
        return not vim.startswith(entry.name, ".")
      end,
    },
  })
end

vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesBufferCreate",
  callback = function(args)
    local buf = args.data.buf_id
    map("n", "g.", toggle_dotfiles, { buffer = buf, desc = "Toggle dotfiles" })
    -- keymaps.lua makes `d` delete without yanking. Restore it in the explorer so
    -- `dd` + `p` can move entries between directories.
    map("n", "d", "d", { buffer = buf, desc = "Delete (yank)" })
    vim.b[buf].minicursorword_disable = true
  end,
})

local function current_file_or_cwd()
  local name = vim.api.nvim_buf_get_name(0)
  if name ~= "" and vim.uv.fs_stat(name) then
    return name
  end
  return vim.uv.cwd()
end

-- Toggle: close the explorer when it is open, otherwise open it at `path`.
local function toggle(path)
  if not files.close() then
    files.open(path, false)
  end
end

map("n", "<leader>E", function()
  toggle(current_file_or_cwd())
end, { desc = "Explorer (current file)" })
map("n", "<leader>e", function()
  toggle(vim.uv.cwd())
end, { desc = "Explorer (cwd)" })
