-- Global statusline for mini.statusline
vim.o.laststatus = 3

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

local function setup_mod(name, opts)
  local ok, mod = pcall(require, "mini." .. name)
  if ok then
    mod.setup(opts or {})
  end
  return ok and mod or nil
end

local icons = setup_mod("icons", {})
if icons and type(icons.mock_nvim_web_devicons) == "function" then
  icons.mock_nvim_web_devicons()
end

setup_mod("statusline", {
  use_icons = true,
  set_vim_settings = false,
})
setup_mod("tabline", {})

local sessions = setup_mod("sessions", {
  autoread = false,
  autowrite = true,
  directory = vim.fn.stdpath("state") .. "/sessions/",
})

if sessions then
  local map = vim.keymap.set
  map("n", "<leader>ps", function()
    sessions.select()
  end, { desc = "Select session" })
  map("n", "<leader>pl", function()
    local latest = sessions.get_latest()
    if latest then
      sessions.read(latest)
    end
  end, { desc = "Restore latest session" })
  map("n", "<leader>pw", function()
    local name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p")
    sessions.write(name)
  end, { desc = "Save current session" })
  map("n", "<leader>pd", function()
    sessions.config.autowrite = false
    vim.notify("Session autowrite disabled for this session", vim.log.levels.INFO)
  end, { desc = "Disable session autowrite" })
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

for _, name in ipairs({
  "pairs",
  "move",
  "splitjoin",
  "indentscope",
  "cursorword",
  "comment",
  "trailspace",
}) do
  setup_mod(name)
end

local trailspace = package.loaded["mini.trailspace"]
if trailspace then
  vim.keymap.set("n", "<leader>cw", function()
    trailspace.trim()
  end, { desc = "Trim trailing whitespace" })
end

setup_mod("jump", {
  mappings = {
    forward = "f",
    backward = "F",
    forward_till = "t",
    backward_till = "T",
    repeat_jump = ";",
  },
  delay = {
    highlight = 250,
    idle_stop = 10000000,
  },
  silent = false,
})

local jump2d = setup_mod("jump2d", {
  mappings = {
    start_jumping = "",
  },
})
if jump2d then
  vim.keymap.set({ "n", "x", "o" }, "<leader>j", function()
    jump2d.start(jump2d.builtin_opts.word_start)
  end, { desc = "Jump2d word start" })
end

local ai = setup_mod("ai", {
  n_lines = 500,
})
if ai and ai.gen_spec and ai.gen_spec.treesitter then
  ai.setup({
    n_lines = 500,
    custom_textobjects = {
      f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
      c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
      a = ai.gen_spec.treesitter({ a = "@parameter.outer", i = "@parameter.inner" }),
    },
  })
end

local hipatterns = setup_mod("hipatterns")
if hipatterns and hipatterns.gen_highlighter and hipatterns.gen_highlighter.hex_color then
  hipatterns.setup({
    highlighters = {
      hex_color = hipatterns.gen_highlighter.hex_color(),
    },
  })
end
