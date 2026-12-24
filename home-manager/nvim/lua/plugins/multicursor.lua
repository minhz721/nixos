-- Multicursor on top of Neovim 0.13's built-in support.
--   Normal  Ctrl+D  cursor on the word under the cursor, jump to the next whole-word match
--   Visual  Ctrl+D  cursor for the selection, select the next match
--   Visual  S       cursor on every match of the selection
-- Matching is literal and case-sensitive.

if vim.fn.has("nvim-0.13") == 0 then
  return
end

local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")

-- Move the primary cursor onto an extra cursor's position, removing that extra cursor.
local function take_primary(lnum, col)
  vim.api.nvim_win_set_cursor(0, { lnum, col })
  for _, m in
    ipairs(vim.api.nvim_buf_get_extmarks(0, mc_ns, { lnum - 1, col }, { lnum - 1, col }, {}))
  do
    vim.api.nvim_buf_del_extmark(0, mc_ns, m[1])
  end
end

vim.keymap.set("n", "<C-d>", function()
  local word = vim.fn.expand("<cword>")
  if word == "" then
    return
  end
  vim.bo.follow = false -- off during the jump, so only the primary moves
  local pos = vim.fn.searchpos([[\<]], "bcn", vim.fn.line("."))
  vim.api.nvim_buf_set_extmark(0, mc_ns, pos[1] - 1, pos[2] - 1, {})
  vim.fn.setreg("/", [[\V\C\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]])
  vim.v.searchforward = 1
  vim.cmd("normal! n")
  local r, c = unpack(vim.api.nvim_win_get_cursor(0))
  take_primary(r, c)
  vim.bo.follow = true
end, { desc = "Multicursor: add cursor and go to next match" })

-- Set the search pattern to the exact selected text. Returns start, end, pattern.
local function select_pattern()
  local s, e = vim.fn.getpos("v"), vim.fn.getpos(".")
  if s[2] > e[2] or (s[2] == e[2] and s[3] > e[3]) then
    s, e = e, s
  end
  local text = vim.fn.getregion(s, e, { type = vim.fn.mode() })
  local escaped = vim.tbl_map(function(l)
    return vim.fn.escape(l, [[\]])
  end, text)
  vim.fn.setreg("/", [[\V\C]] .. table.concat(escaped, [[\n]]))
  vim.bo.follow = false
  return s, e, vim.fn.getreg("/")
end

vim.keymap.set("x", "<C-d>", function()
  local s, e, pat = select_pattern()
  vim.api.nvim_win_set_cursor(0, { e[2], e[3] - 1 })
  local m = vim.fn.searchpos(pat, "W")
  if m[1] == 0 then
    vim.cmd("normal! \27gv")
    vim.bo.follow = true
    return
  end
  local me = vim.fn.searchpos(pat, "cenW")
  vim.cmd("normal! \27")
  vim.api.nvim_buf_set_mark(0, "<", s[2], s[3] - 1, {})
  vim.api.nvim_buf_set_mark(0, ">", me[1], me[2] - 1, {})
  vim.cmd("normal! gvzqgn")
  take_primary(m[1], m[2] - 1)
  vim.cmd("normal! gn\27")
  vim.bo.follow = true
  vim.api.nvim_feedkeys("gv", "n", false)
end, { desc = "Multicursor: add cursor at next match of selection" })

vim.keymap.set("x", "S", function()
  local s = select_pattern()
  vim.cmd("normal! \27")
  local view = vim.fn.winsaveview()
  vim.cmd("normal! ggVGzqgn")
  vim.fn.winrestview(view)
  take_primary(s[2], s[3] - 1)
  vim.cmd("normal! gn\27")
  vim.bo.follow = true
  vim.api.nvim_feedkeys("gv", "n", false)
end, { desc = "Multicursor: cursor at every match of selection" })
