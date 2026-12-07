-- flash.nvim: loaded the first time one of its keys is pressed.
--
-- `s` / `S` are NOT used here because keymaps.lua already maps them to
-- "substitute without yanking". Jumping lives on <leader>j / <leader>J instead.
local map = vim.keymap.set
local loaded = false
local failed = false

local function flash()
  if loaded then
    return require("flash")
  end
  if failed then
    return nil
  end

  pcall(vim.cmd.packadd, "flash.nvim")
  local ok, mod = pcall(require, "flash")
  if not ok then
    failed = true
    vim.notify("flash.nvim is not installed", vim.log.levels.WARN)
    return nil
  end

  mod.setup({
    modes = {
      -- Keep native f/F/t/T. Flash's char mode would also take over `;` and `,`,
      -- and `,` is the leader key here.
      char = { enabled = false },
    },
  })

  loaded = true
  return mod
end

local function jump(method)
  return function()
    local f = flash()
    if f then
      f[method]()
    end
  end
end

map({ "n", "x", "o" }, "<leader>j", jump("jump"), { desc = "Flash jump" })
map({ "n", "x", "o" }, "<leader>J", jump("treesitter"), { desc = "Flash treesitter" })
map("o", "r", jump("remote"), { desc = "Flash remote" })
map({ "o", "x" }, "R", jump("treesitter_search"), { desc = "Flash treesitter search" })
