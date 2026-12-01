local map = vim.keymap.set

require("snacks").setup({
  explorer = { enabled = false },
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
