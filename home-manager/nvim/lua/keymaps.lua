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

-- Enter Insert mode one character forward (same as `a`)
map("n", "i", "a", { desc = "Insert after cursor" })

-- Undo & Redo
map("n", "<C-z>", "u", { desc = "Undo" })
map("i", "<C-z>", "<C-o>u", { desc = "Undo" })
map({ "n", "i" }, "<C-S-z>", "<Esc><C-r>", { desc = "Redo" })
map({ "n", "i" }, "<C-S-r>", "<Esc><C-r>", { desc = "Redo" })

-- Copy / Cut / Paste
-- Ctrl+V is handled by foot (clipboard paste), so Neovim never receives it.
map("x", "<C-c>", '"+y', { desc = "Copy selection" })
map("x", "<C-x>", '"+d', { desc = "Cut selection" })
map("n", "<C-x>", '"+dd', { desc = "Cut current line" })
map("i", "<C-x>", '<Esc>"+ddi', { desc = "Cut current line" })

-- Paste over a selection without replacing the unnamed register with the old text.
-- The system clipboard is only touched by the explicit "+ mappings above.
map("x", "p", "P", { desc = "Paste over selection without losing the yanked text" })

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

-- Lazygit: tmux popup inside tmux, otherwise a terminal tab.
map("n", "<leader>gg", function()
  if vim.fn.executable("lazygit") ~= 1 then
    vim.notify("lazygit is not installed", vim.log.levels.WARN)
    return
  end
  if vim.env.TMUX then
    vim.fn.jobstart(
      { "tmux", "display-popup", "-E", "-w", "90%", "-h", "90%", "-d", vim.fn.getcwd(), "lazygit" },
      { detach = true }
    )
  else
    vim.cmd("tabnew | terminal lazygit")
    vim.cmd("startinsert")
  end
end, { desc = "Lazygit" })

-- Buffers: list them, then type a name or number (Tab completes)
map("n", "<leader>fb", ":ls<CR>:b ", { desc = "Find buffers" })

-- All diagnostics in the quickfix list
map("n", "<leader>fd", vim.diagnostic.setqflist, { desc = "Find diagnostics" })
