-- Yazi file manager in a floating window. Loaded on first use.
local loaded = false

local function load()
  local yazi = loaded and require("yazi")
  if not yazi then
    pcall(vim.cmd.packadd, "yazi.nvim")
    local ok
    ok, yazi = pcall(require, "yazi")
    if not ok then
      vim.notify("yazi.nvim is not installed", vim.log.levels.WARN)
      return nil
    end
    yazi.setup({ open_for_directories = true })
    loaded = true
  end
  return yazi
end

vim.keymap.set("n", "<leader>e", function()
  local yazi = load()
  if yazi then
    yazi.yazi(nil, vim.fn.getcwd())
  end
end, { desc = "Explorer (Yazi, working directory)" })

vim.keymap.set("n", "<leader>E", function()
  local yazi = load()
  if yazi then
    yazi.yazi()
  end
end, { desc = "Explorer (Yazi, at current file)" })

-- `nvim .` / `nvim some/dir`: set up once the UI is ready, so Yazi opens the directory.
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  vim.api.nvim_create_autocmd("UIEnter", { once = true, callback = load })
end
