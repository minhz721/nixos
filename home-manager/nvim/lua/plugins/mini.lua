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

-- Make the active buffer obvious (VSCode Dark+ tab colours): it shares the editor
-- background, is bold and gets a blue underline; every other buffer sits on a
-- darker tab background with dimmer text. Modified buffers use a yellow text colour.
local function set_tabline_colors()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local active_bg = normal.bg and string.format("#%06x", normal.bg) or "#1f1f1f"
  local inactive_bg = "#2d2d2d"
  local accent = "#007acc"

  local function set(name, spec)
    vim.api.nvim_set_hl(0, name, spec)
  end

  -- Focused buffer
  set(
    "MiniTablineCurrent",
    { fg = "#ffffff", bg = active_bg, bold = true, underline = true, sp = accent }
  )
  set(
    "MiniTablineModifiedCurrent",
    { fg = "#e2c08d", bg = active_bg, bold = true, underline = true, sp = accent }
  )

  -- Buffer shown in another window (splits), but not focused
  set("MiniTablineVisible", { fg = "#cccccc", bg = inactive_bg })
  set("MiniTablineModifiedVisible", { fg = "#e2c08d", bg = inactive_bg })

  -- Hidden buffers
  set("MiniTablineHidden", { fg = "#808080", bg = inactive_bg })
  set("MiniTablineModifiedHidden", { fg = "#a89868", bg = inactive_bg })

  set("MiniTablineFill", { bg = "#252526" })
end

set_tabline_colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_tabline_colors })

-- Cursorword (highlight word under cursor)
setup_mod("cursorword", { delay = 200 })

-- Indent scope: a line for the block the cursor is in.
-- Text objects: `cii` / `dii` / `yii` (block), `ai` (block with its border line).
-- Jumps: `[i` to the block start, `]i` to the block end.
setup_mod("indentscope", {
  symbol = "│",
  draw = { delay = 100 },
  options = { try_as_border = true },
  mappings = {
    object_scope = "ii",
    object_scope_with_border = "ai",
    goto_top = "[i",
    goto_bottom = "]i",
  },
})

-- Git diff signs & hunk actions (replaces gitsigns.nvim)
local diff = setup_mod("diff", {
  view = {
    style = "sign",
    signs = { add = "▎", change = "▎", delete = "" },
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
