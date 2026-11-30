local map = vim.keymap.set

require("snacks").setup({
  explorer = { enabled = true, replace_netrw = true },
  picker = {
    enabled = true,
    actions = {
      replace_matches = function(picker)
        local search = picker.input:get()
        if not search or search == "" then
          vim.notify("Search", vim.log.levels.WARN)
          return
        end

        local items = picker:selected({ fallback = true })
        if #items == 0 then
          return
        end

        local qf_items = {}
        for _, item in ipairs(items) do
          local file = item.file or (item.buf and vim.api.nvim_buf_get_name(item.buf))
          if file and file ~= "" then
            table.insert(qf_items, {
              filename = file,
              lnum = item.pos and item.pos[1] or 1,
              col = item.pos and item.pos[2] or 1,
              text = item.text or "",
            })
          end
        end

        vim.fn.setqflist({}, " ", { title = "Replace: " .. search, items = qf_items })
        picker:close()

        vim.ui.input({ prompt = string.format("Replace '%s' with: ", search) }, function(replace)
          if not replace then
            return
          end
          local esc_old = vim.fn.escape(search, "/\\")
          local esc_new = vim.fn.escape(replace, "/\\&")
          vim.cmd(string.format("silent! cfdo %%s/%s/%s/ge | update", esc_old, esc_new))
          vim.notify(string.format("Replaced '%s' -> '%s'", search, replace))
        end)
      end,
    },
    win = {
      input = {
        keys = {
          ["<C-r>"] = { "replace_matches", mode = { "i", "n" } },
        },
      },
    },
  },
  notifier = { enabled = true, timeout = 3000 },
  input = { enabled = true },
  scroll = {
    enabled = true,
    animate = { duration = { step = 10, total = 100 }, easing = "linear" },
  },
  indent = {
    enabled = true,
    char = "│",
    animate = { enabled = false },
    scope = { enabled = true },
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

-- LSP / diagnostics
map("n", "<leader>fs", pick("lsp_symbols"), { desc = "Document symbols" })
map("n", "<leader>fS", pick("lsp_workspace_symbols"), { desc = "Workspace symbols" })
map("n", "<leader>fd", pick("diagnostics_buffer"), { desc = "Document diagnostics" })
map("n", "<leader>fD", pick("diagnostics"), { desc = "Workspace diagnostics" })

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
end)
