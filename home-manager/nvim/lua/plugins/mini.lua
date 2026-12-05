local map = vim.keymap.set
vim.o.laststatus = 3 -- one global statusline

local function setup_mod(name, opts)
  local ok, mod = pcall(require, "mini." .. name)
  if ok then
    mod.setup(opts or {})
  end
  return ok and mod or nil
end

-- Icons, Statusline & Tabline
local icons = setup_mod("icons")
if icons and type(icons.mock_nvim_web_devicons) == "function" then
  icons.mock_nvim_web_devicons()
end

setup_mod("statusline", {
  use_icons = true,
  set_vim_settings = false,
})
setup_mod("tabline")

-- Cursorword (highlight word under cursor)
setup_mod("cursorword", { delay = 200 })

-- Indent scope line for the current scope (replaces snacks.indent), no animation
local ok_is, indentscope = pcall(require, "mini.indentscope")
if ok_is then
  indentscope.setup({
    symbol = "│",
    options = { try_as_border = true },
    draw = { animation = indentscope.gen_animation.none() },
  })

  local group = vim.api.nvim_create_augroup("UserIndentscope", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "help", "man", "minifiles", "qf", "gitcommit" },
    callback = function()
      vim.b.miniindentscope_disable = true
    end,
  })
  vim.api.nvim_create_autocmd("TermOpen", {
    group = group,
    callback = function()
      vim.b.miniindentscope_disable = true
    end,
  })
end

-- Git diff signs & hunk actions (replaces gitsigns.nvim)
local diff = setup_mod("diff", {
  view = {
    style = "sign",
    signs = { add = "▎", change = "▎", delete = "" },
  },
  mappings = {
    apply = "gh",
    reset = "gH",
    textobject = "gh",
    goto_first = "[H",
    goto_prev = "[h",
    goto_next = "]h",
    goto_last = "]H",
  },
})
if diff then
  map("n", "<leader>gp", function()
    diff.toggle_overlay(0)
  end, { desc = "Preview git diff overlay" })
end

-- Buffers (mini.bufremove)
local bufremove = setup_mod("bufremove")
if bufremove then
  map("n", "<leader>bd", function()
    bufremove.delete(0, false)
  end, { desc = "Close current buffer" })

  map("n", "<leader>bo", function()
    local current = vim.api.nvim_get_current_buf()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if buf ~= current and vim.bo[buf].buflisted then
        bufremove.delete(buf, false)
      end
    end
  end, { desc = "Close other buffers" })

  map("n", "<leader>ba", function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].buflisted then
        bufremove.delete(buf, false)
      end
    end
  end, { silent = true, desc = "Close all open buffers" })
end
