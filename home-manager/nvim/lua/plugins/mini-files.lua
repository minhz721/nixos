-- mini.files: file explorer with Miller columns. Create, rename, move and delete by editing the
-- text of the buffer, then press `=` to apply (a confirmation dialog lists the changes).
-- It is part of mini.nvim, which is already loaded at startup, so it costs no extra plugin.
--
-- Keys inside the explorer: `l` / `h` go in / out, `<CR>` opens the file and closes the explorer,
-- `q` closes, `=` applies the edits, `<BS>` resets, `@` jumps to the cwd, `g?` shows the help.
local map = vim.keymap.set

local ok, files = pcall(require, "mini.files")
if not ok then
  return
end

files.setup({
  content = {
    -- Show dotfiles, but never the .git directory.
    filter = function(entry)
      return entry.name ~= ".git"
    end,
  },
  mappings = {
    go_in_plus = "<CR>",
  },
  options = {
    use_as_default_explorer = true, -- `nvim .` and `:e dir` open mini.files (netrw is disabled)
    permanent_delete = true,
  },
})

-- Toggle at the current file. `close()` returns nil when nothing was open.
map("n", "<leader>E", function()
  if files.close() ~= nil then
    return
  end
  local name = vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) or ""
  if not pcall(files.open, name ~= "" and name or nil, false) then
    files.open(vim.uv.cwd(), false)
  end
end, { desc = "Explorer (current file)" })

-- Open at the project root (the working directory).
map("n", "<leader>e", function()
  files.open(vim.uv.cwd(), false)
end, { desc = "Explorer (project root)" })
