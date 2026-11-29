local map = vim.keymap.set

local function setup_mod(name, opts)
  local ok, mod = pcall(require, "mini." .. name)
  if ok then
    mod.setup(opts or {})
  end
  return ok and mod or nil
end

vim.opt.sessionoptions = {
  "buffers",
  "curdir",
  "tabpages",
  "winsize",
  "help",
  "globals",
  "skiprtp",
  "folds",
}

local auto_restore = false

local session_dir = vim.fn.stdpath("state") .. "/sessions/"
vim.fn.mkdir(session_dir, "p")

local sessions = setup_mod("sessions", {
  autoread = false,
  autowrite = false,
  directory = session_dir,
  verbose = { read = false, write = false, delete = true },
})

if sessions then
  local save_on_exit = true

  local function session_name()
    return (vim.fn.getcwd():gsub("[/\\:]", "%%"))
  end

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

  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      if save_on_exit and should_save() then
        pcall(sessions.write, session_name())
      end
    end,
  })

  local function restore()
    local name = session_name()
    if sessions.detected[name] then
      sessions.read(name)
    else
      vim.notify("No saved session for this directory", vim.log.levels.INFO)
    end
  end

  map("n", "<leader>pl", restore, { desc = "Restore session of this directory" })
  map("n", "<leader>ps", function()
    sessions.select()
  end, { desc = "Select session" })
  map("n", "<leader>pw", function()
    sessions.write(session_name())
  end, { desc = "Save session now" })
  map("n", "<leader>pd", function()
    save_on_exit = false
    vim.notify("This session will not be saved on exit", vim.log.levels.INFO)
  end, { desc = "Don't save session on exit" })

  if
    auto_restore
    and vim.fn.argc(-1) == 0
    and vim.api.nvim_buf_get_name(0) == ""
    and sessions.detected[session_name()]
  then
    sessions.read(session_name())
  end
end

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

-- Current-scope line (Snacks.indent draws the plain guides)
setup_mod("indentscope", { symbol = "│" })
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "help", "snacks_*" },
  callback = function()
    vim.b.miniindentscope_disable = true
  end,
})

local trailspace = setup_mod("trailspace")
if trailspace then
  map("n", "<leader>cw", trailspace.trim, { desc = "Trim trailing whitespace" })
end

-- Text objects (single setup; treesitter specs are resolved lazily)
local ok_ai, ai = pcall(require, "mini.ai")
if ok_ai then
  ai.setup({
    n_lines = 500,
    custom_textobjects = {
      f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
      c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
      a = ai.gen_spec.treesitter({ a = "@parameter.outer", i = "@parameter.inner" }),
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
