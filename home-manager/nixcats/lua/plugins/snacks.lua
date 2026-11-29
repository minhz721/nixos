local map = vim.keymap.set

require("snacks").setup({
  explorer = { enabled = true, replace_netrw = true },
  picker = { enabled = true },
  notifier = { enabled = true, timeout = 3000 },
  input = { enabled = true },
  indent = {
    enabled = true,
    char = "│",
    animate = { enabled = false },
    scope = { enabled = false },
  },
  scroll = {
    enabled = true,
    animate = { duration = { step = 10, total = 100 }, easing = "linear" },
  },
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  words = { enabled = true },
  lazygit = { enabled = true },
})

local function pick(source, opts)
  return function()
    Snacks.picker[source](opts)
  end
end

-- Explorer
map("n", "<leader>e", function()
  Snacks.explorer()
end, { desc = "Toggle file explorer" })

-- Find (Snacks.picker)
map("n", "<leader><space>", pick("smart"), { desc = "Smart find files" })
map("n", "<leader>ff", pick("files"), { desc = "Find files" })
map("n", "<leader>fg", pick("grep"), { desc = "Search project" })
map("n", "<leader>fc", pick("lines"), { desc = "Search current file" })
map("n", "<leader>fb", pick("buffers"), { desc = "Find buffers" })
map("n", "<leader>fh", pick("help"), { desc = "Search help tags" })
map("n", "<leader>fr", pick("recent"), { desc = "Recent files" })
map({ "n", "x" }, "<leader>fw", pick("grep_word"), { desc = "Search word / selection" })
map("n", "<leader>fk", pick("keymaps"), { desc = "Search keymaps" })
map("n", "<leader>fC", pick("commands"), { desc = "Commands" })
map("n", "<leader>fR", pick("resume"), { desc = "Resume last search" })

-- LSP / diagnostics / TODO
map("n", "<leader>fs", pick("lsp_symbols"), { desc = "Document symbols" })
map("n", "<leader>fS", pick("lsp_workspace_symbols"), { desc = "Workspace symbols" })
map("n", "<leader>fd", pick("diagnostics_buffer"), { desc = "Document diagnostics" })
map("n", "<leader>fD", pick("diagnostics"), { desc = "Workspace diagnostics" })
map("n", "<leader>ft", pick("todo_comments"), { desc = "TODO comments" })

-- Words / notifications
map({ "n", "t" }, "]]", function()
  Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })
map({ "n", "t" }, "[[", function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = "Prev reference" })
map("n", "<leader>nn", function()
  Snacks.notifier.show_history()
end, { desc = "Notification history" })
map("n", "<leader>nd", function()
  Snacks.notifier.hide()
end, { desc = "Dismiss notifications" })

-- Buffers (Snacks.bufdelete)
map("n", "<leader>ba", function()
  Snacks.bufdelete.all()
end, { silent = true, desc = "Close all open buffers" })
map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Close current buffer" })
map("n", "<leader>bo", function()
  Snacks.bufdelete.other()
end, { desc = "Close other buffers" })

-- Git & file rename
map("n", "<leader>gg", function()
  Snacks.lazygit()
end, { desc = "Lazygit" })
map("n", "<leader>gl", function()
  Snacks.lazygit.log()
end, { desc = "Lazygit log" })
map("n", "<leader>gf", function()
  Snacks.lazygit.log_file()
end, { desc = "Lazygit file history" })
map({ "n", "x" }, "<leader>gB", function()
  Snacks.gitbrowse()
end, { desc = "Open in browser" })
map("n", "<leader>cR", function()
  Snacks.rename.rename_file()
end, { desc = "Rename file (LSP)" })

-- Toggles
pcall(function()
  Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>tw")
  Snacks.toggle.option("relativenumber", { name = "Relative number" }):map("<leader>tn")
  Snacks.toggle.diagnostics():map("<leader>td")
  Snacks.toggle.treesitter():map("<leader>tT")
  Snacks.toggle.indent():map("<leader>ti")
end)
