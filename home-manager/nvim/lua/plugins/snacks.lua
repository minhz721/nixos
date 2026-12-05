local map = vim.keymap.set

require("snacks").setup({
  explorer = {
    enabled = true,
    replace_netrw = true,
    trash = false, -- delete permanently (same behaviour as the old oil.nvim config)
  },
  indent = {
    enabled = true,
    char = "│",
    animate = { enabled = false },
    scope = { enabled = true },
  },
  lazygit = { enabled = true },
  bigfile = { enabled = true },
  quickfile = { enabled = true },
})

-- Explorer
map("n", "<leader>e", function()
  Snacks.explorer()
end, { desc = "Explorer" })
map("n", "<leader>E", function()
  Snacks.explorer.reveal()
end, { desc = "Explorer (reveal current file)" })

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
