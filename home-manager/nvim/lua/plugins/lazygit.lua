local map = vim.keymap.set

-- Run lazygit in a centered floating terminal; no plugin needed.
local function lazygit(args)
  if vim.fn.executable("lazygit") ~= 1 then
    vim.notify("lazygit is not installed", vim.log.levels.WARN)
    return
  end

  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.9)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2) - 1,
    style = "minimal",
    border = "rounded",
  })

  vim.fn.jobstart(vim.list_extend({ "lazygit" }, args or {}), {
    term = true,
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
      -- Pick up changes lazygit made on disk.
      vim.cmd("checktime")
    end,
  })
  vim.cmd("startinsert")
end

map("n", "<leader>gg", function()
  lazygit()
end, { desc = "Lazygit" })
map("n", "<leader>gl", function()
  lazygit({ "log" })
end, { desc = "Lazygit log" })
map("n", "<leader>gf", function()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    lazygit()
  else
    lazygit({ "log", "-f", file })
  end
end, { desc = "Lazygit file history" })
