-- fff.nvim: file finder and live grep. It keeps its own in-memory file index (native library from
-- nixpkgs), ranks files by how often you open them, and honours .gitignore. It only does files
-- and grep; buffers, LSP symbols, diagnostics... are left to Neovim's native commands.
local map = vim.keymap.set

local loaded = false
local failed = false

local function load()
  if loaded then
    return true
  end
  if failed then
    return false
  end
  pcall(vim.cmd.packadd, "fff.nvim")
  local ok, fff = pcall(require, "fff")
  if not ok then
    failed = true
    vim.notify("fff.nvim is not installed", vim.log.levels.WARN)
    return false
  end
  fff.setup({
    keymaps = {
      -- foot grabs Ctrl+V for paste before Neovim sees it.
      select_vsplit = "<M-v>",
    },
  })
  loaded = true
  return true
end

-- Call require("fff")[name](opts) after loading the plugin.
local function run(name, opts)
  if not load() then
    return
  end
  local fff = require("fff")
  if type(fff[name]) ~= "function" then
    vim.notify("fff.nvim has no function called " .. name, vim.log.levels.WARN)
    return
  end
  fff[name](opts)
end

-- Text of the current visual selection (lines joined with a space).
local function visual_text()
  local region = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
  return table.concat(region, " ")
end

-- Comment tags highlighted in options.lua.
local todo_pattern = [[\b(TODO|FIXME|HACK|NOTE)\b]]

-- Files
map("n", "<leader>ff", function()
  run("find_files")
end, { desc = "Find files" })

-- Project search
map("n", "<leader>fg", function()
  run("live_grep")
end, { desc = "Search project" })

-- Word under the cursor / visual selection
map("n", "<leader>fw", function()
  run("live_grep", { query = vim.fn.expand("<cword>") })
end, { desc = "Search current word" })
map("x", "<leader>fw", function()
  local query = visual_text()
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  run("live_grep", { query = query })
end, { desc = "Search selection" })

-- TODO / FIXME / HACK / NOTE comments (needs regex mode)
map("n", "<leader>ft", function()
  run("live_grep", { query = todo_pattern, grep = { modes = { "regex", "plain" } } })
end, { desc = "Search TODO comments" })

-- Load the plugin when Neovim is idle right after startup, so the first picker opens instantly.
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    vim.defer_fn(load, 50)
  end,
})
