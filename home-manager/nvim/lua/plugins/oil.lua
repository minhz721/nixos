-- Oil is loaded only when the file explorer is first opened.
local map = vim.keymap.set
local loaded = false
local failed = false

local function open_oil()
  if failed then
    return
  end

  if not loaded then
    local ok_pack = pcall(vim.cmd.packadd, "oil.nvim")
    if not ok_pack then
      failed = true
      vim.notify("Could not load oil.nvim", vim.log.levels.ERROR)
      return
    end

    local ok, oil = pcall(require, "oil")
    if not ok then
      failed = true
      vim.notify("oil.nvim is not installed", vim.log.levels.ERROR)
      return
    end

    oil.setup({
      columns = { "icon" },
      delete_to_trash = false,
      skip_confirm_for_simple_edits = false,
      watch_for_changes = true,
      view_options = {
        show_hidden = true,
      },
      keymaps = {
        ["g?"] = "actions.show_help",
        ["<CR>"] = "actions.select",
        ["<C-s>"] = "actions.select_vsplit",
        ["<C-h>"] = "actions.select_split",
        ["<C-t>"] = "actions.select_tab",
        ["<C-p>"] = "actions.preview",
        ["<C-c>"] = "actions.close",
        ["<C-l>"] = "actions.refresh",
        ["-"] = "actions.parent",
        ["_"] = "actions.open_cwd",
        ["`"] = "actions.cd",
        ["~"] = "actions.tcd",
        ["g."] = "actions.toggle_hidden",
        ["g\\"] = "actions.toggle_trash",
        ["gs"] = "actions.change_sort",
        ["gx"] = "actions.open_external",
        ["q"] = "actions.close",
      },
    })

    loaded = true
  end

  require("oil").open()
end

map("n", "<leader>e", open_oil, { desc = "Open Oil file manager" })
