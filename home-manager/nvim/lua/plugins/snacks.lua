local map = vim.keymap.set

-- Snacks is only used for: indent guides, big-file handling, quick first paint of the
-- opened file and lazygit. Finding is fzf-lua, the file explorer is mini.files.
require("snacks").setup({
  -- VSCode-style guides: every indent level, plus a brighter guide for the current scope.
  indent = {
    enabled = true,
    char = "│",
    animate = { enabled = false },
    scope = { enabled = true },
  },
  -- Files above 1 MiB get filetype `bigfile`: no treesitter, LSP or heavy UI plugins.
  bigfile = { enabled = true, size = 1024 * 1024 },
  quickfile = { enabled = true },
  lazygit = { enabled = true },
  scroll = {
    enabled = true,
    animate = {
      duration = { step = 15, total = 150 },
      easing = "linear",
    },
    animate_repeat = {
      delay = 100,
      duration = { step = 5, total = 50 },
      easing = "linear",
    },
  },
})

-- VSCode Dark+ colours (editorIndentGuide.background / activeBackground).
local function set_indent_colors()
  vim.api.nvim_set_hl(0, "SnacksIndent", { fg = "#404040", nocombine = true })
  vim.api.nvim_set_hl(0, "SnacksIndentScope", { fg = "#707070", nocombine = true })
end
set_indent_colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_indent_colors })

-- Lazygit
map("n", "<leader>gg", function()
  Snacks.lazygit()
end, { desc = "Lazygit" })
map("n", "<leader>gl", function()
  Snacks.lazygit.log()
end, { desc = "Lazygit log" })
map("n", "<leader>gf", function()
  Snacks.lazygit.log_file()
end, { desc = "Lazygit file history" })
