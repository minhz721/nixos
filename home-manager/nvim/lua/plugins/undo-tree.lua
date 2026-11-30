local loaded = false

vim.keymap.set("n", "<leader>u", function()
  if not loaded then
    loaded = true
    pcall(vim.cmd, "packadd nvim.undotree")
  end
  vim.cmd("Undotree")
end, { desc = "Toggle undo tree" })
