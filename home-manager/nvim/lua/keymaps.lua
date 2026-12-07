local map = vim.keymap.set

-- File operations
map({ "n", "i", "x" }, "<C-s>", "<Esc><cmd>write<CR>", {
  silent = true,
  desc = "Save file",
})
map({ "n", "x" }, "<leader>w", "<Esc><cmd>write<CR>", {
  silent = true,
  desc = "Write file and return to Normal mode",
})

-- Select all
map("n", "<C-a>", "gg<S-v>G", {
  desc = "Select all",
})

-- Undo & Redo
map("n", "<C-z>", "u", { desc = "Undo" })
map("i", "<C-z>", "<C-o>u", { desc = "Undo" })
map({ "n", "i" }, "<C-S-z>", "<Esc><C-r>", { desc = "Redo" })
map({ "n", "i" }, "<C-S-r>", "<Esc><C-r>", { desc = "Redo" })

-- Copy / Cut / Paste
map("x", "<C-c>", '"+y', { desc = "Copy selection" })
map("x", "<C-x>", '"+d', { desc = "Cut selection" })
map("n", "<C-x>", '"+dd', { desc = "Cut current line" })
map("i", "<C-x>", '<Esc>"+ddi', { desc = "Cut current line" })
map("x", "<C-v>", '"+P', { desc = "Paste clipboard over selection without losing clipboard" })

-- Delete without overwriting system clipboard
map({ "n", "x" }, "d", '"_d', { desc = "Delete without yanking" })
map({ "n", "x" }, "D", '"_D', { desc = "Delete to end of line without yanking" })
map({ "n", "x" }, "x", '"_x', { desc = "Delete character without yanking" })
map({ "n", "x" }, "c", '"_c', { desc = "Change without yanking" })
map({ "n", "x" }, "C", '"_C', { desc = "Change to end of line without yanking" })
map({ "n", "x" }, "s", '"_s', { desc = "Substitute without yanking" })
map({ "n", "x" }, "S", '"_S', { desc = "Substitute line without yanking" })
map("n", "X", '"_X', { desc = "Delete character before cursor without yanking" })
map("x", "p", "P", { desc = "Paste over selection without losing clipboard" })

-- Duplicate line up/down
map("n", "<C-A-down>", "<cmd>t.<cr>", { desc = "Duplicate line down" })
map("n", "<C-A-up>", "<cmd>t.-1<cr>", { desc = "Duplicate line up" })
map("i", "<C-A-down>", "<Esc><cmd>t.<cr>gi", { desc = "Duplicate line down" })
map("i", "<C-A-up>", "<Esc><cmd>t.-1<cr>gi", { desc = "Duplicate line up" })
map("x", "<C-A-down>", ":t'><cr>gv", { silent = true, desc = "Duplicate selection down" })
map("x", "<C-A-up>", ":t'<-1<cr>gv", { silent = true, desc = "Duplicate selection up" })

-- Move lines & indentation
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<Esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<Esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<cr>gv=gv", { silent = true, desc = "Move selection down" })
map("x", "<A-k>", ":m '<-2<cr>gv=gv", { silent = true, desc = "Move selection up" })
map("x", "<Tab>", ">gv", { desc = "Indent selection" })
map("x", "<S-Tab>", "<gv", { desc = "Outdent selection" })

-- Buffer navigation
map("n", "<Tab>", "<cmd>bnext<CR>", {
  desc = "Next buffer",
})
map("n", "<S-Tab>", "<cmd>bprevious<CR>", {
  desc = "Previous buffer",
})

-- Leader shortcuts
map("n", "<leader>/", "gcc", {
  remap = true,
  desc = "Toggle comment",
})
map("x", "<leader>/", "gc", {
  remap = true,
  desc = "Toggle comment",
})
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit Neovim" })

-- Trim trailing whitespace (replaces mini.trailspace)
map("n", "<leader>cw", function()
  local view = vim.fn.winsaveview()
  vim.cmd([[keeppatterns %s/\s\+$//e]])
  vim.fn.winrestview(view)
end, { desc = "Trim trailing whitespace" })

vim.keymap.set("x", "gx", "<Nop>", { desc = "Disable xdg-open on visual selection" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
