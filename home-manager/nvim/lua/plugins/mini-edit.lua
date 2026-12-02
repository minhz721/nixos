local map = vim.keymap.set

local function setup_mod(name, opts)
  local ok, mod = pcall(require, "mini." .. name)
  if ok then
    mod.setup(opts or {})
  end
  return ok and mod or nil
end

-- Sessions (built-in :mksession): the files open in a directory are saved when
-- Neovim exits and restored with <leader>pl. One session file per working directory.
vim.opt.sessionoptions = {
  "buffers",
  "curdir",
  "tabpages",
  "winsize",
  "help",
  "globals",
  "skiprtp",
}

local session_dir = vim.fn.stdpath("state") .. "/sessions/"
vim.fn.mkdir(session_dir, "p")

-- Automatically delete session files older than 7 days
local function cleanup_old_sessions()
  local max_age = 7 * 24 * 60 * 60
  local now = os.time()
  for name, kind in vim.fs.dir(session_dir) do
    if kind == "file" and name:sub(-4) == ".vim" then
      local full_path = session_dir .. name
      local stat = vim.uv.fs_stat(full_path)
      if stat and (now - stat.mtime.sec) > max_age then
        os.remove(full_path)
      end
    end
  end
end
cleanup_old_sessions()

local function session_file()
  -- the cwd as a file name: replace path separators
  return session_dir .. (vim.fn.getcwd():gsub("[/\\:]", "%%")) .. ".vim"
end

-- Save only when real files are open, and never for `git commit` / rebase editors.
local function should_save()
  local found = false
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buftype == ""
      and vim.api.nvim_buf_get_name(buf) ~= ""
    then
      local ft = vim.bo[buf].filetype
      if ft == "gitcommit" or ft == "gitrebase" then
        return false
      end
      found = true
    end
  end
  return found
end

local function save()
  -- File explorer / picker side windows must not end up in the session.
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    local ft = vim.bo[buf].filetype
    if (ft == "oil" or ft:find("^snacks_")) and #vim.api.nvim_list_wins() > 1 then
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
  -- Oil is lazy-loaded, so an `oil://` buffer in a session would not restore
  -- correctly. Drop any that remain (e.g. Oil open in the only window).
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].filetype == "oil" then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
  end
  -- fnameescape also escapes the `%` used in the file name
  vim.cmd("mksession! " .. vim.fn.fnameescape(session_file()))
end

local function restore()
  local file = session_file()
  if vim.fn.filereadable(file) ~= 1 then
    vim.notify("No saved session for this directory", vim.log.levels.INFO)
    return
  end
  local ok, err = pcall(vim.cmd, "source " .. vim.fn.fnameescape(file))
  if not ok then
    vim.notify(err, vim.log.levels.ERROR)
  end
end

local save_on_exit = true
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    if save_on_exit and should_save() then
      pcall(save)
    end
  end,
})

map("n", "<leader>pl", restore, { desc = "Restore session of this directory" })
map("n", "<leader>pd", function()
  save_on_exit = false
  vim.notify("This session will not be saved on exit", vim.log.levels.INFO)
end, { desc = "Don't save session on exit" })
map("n", "<leader>px", function()
  local file = session_file()
  if vim.fn.filereadable(file) == 1 then
    os.remove(file)
    save_on_exit = false
    vim.notify("Deleted session for this directory", vim.log.levels.INFO)
  else
    vim.notify("No session file to delete", vim.log.levels.INFO)
  end
end, { desc = "Delete session of this directory" })

-- Surround: `gs` prefix
setup_mod("surround", {
  mappings = {
    add = "gsa",
    delete = "gsd",
    find = "gsf",
    find_left = "gsF",
    highlight = "gsh",
    replace = "gsr",
    update_n_lines = "gsn",
  },
})

for _, name in ipairs({ "pairs", "splitjoin" }) do
  setup_mod(name)
end

-- Text objects: mini.ai + Treesitter textobjects
local ok_ai, ai = pcall(require, "mini.ai")
if ok_ai then
  local spec_ts = ai.gen_spec.treesitter
  ai.setup({
    n_lines = 500,
    custom_textobjects = {
      f = spec_ts({ a = "@function.outer", i = "@function.inner" }),
      c = spec_ts({ a = "@class.outer", i = "@class.inner" }),
      o = spec_ts({
        a = { "@block.outer", "@conditional.outer", "@loop.outer" },
        i = { "@block.inner", "@conditional.inner", "@loop.inner" },
      }),
      a = spec_ts({ a = "@parameter.outer", i = "@parameter.inner" }),
    },
  })
end

-- Hex colour preview (single setup)
local ok_hi, hipatterns = pcall(require, "mini.hipatterns")
if ok_hi then
  hipatterns.setup({
    highlighters = {
      hex_color = hipatterns.gen_highlighter.hex_color(),
    },
  })
end
