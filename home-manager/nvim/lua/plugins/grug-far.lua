local map = vim.keymap.set
local loaded = false

local function grug()
  if not loaded then
    loaded = true
    pcall(vim.cmd.packadd, "grug-far.nvim")
    local ok, grug_far = pcall(require, "grug-far")
    if ok then
      grug_far.setup({
        keymaps = {
          close = { n = "q" },
        },
      })
    end
  end
  local ok, grug_far = pcall(require, "grug-far")
  if not ok then
    vim.notify("grug-far.nvim is not installed", vim.log.levels.WARN)
    return nil
  end
  return grug_far
end

map("n", "<leader>sr", function()
  local g = grug()
  if g then
    g.open({ prefills = { search = vim.fn.expand("<cword>") } })
  end
end, { desc = "Search & replace (project)" })

map("n", "<leader>sR", function()
  local g = grug()
  if g then
    g.open({ prefills = { paths = vim.fn.expand("%") } })
  end
end, { desc = "Search & replace (current file)" })

map("x", "<leader>sr", function()
  local g = grug()
  if g then
    g.with_visual_selection()
  end
end, { desc = "Search & replace selection" })
