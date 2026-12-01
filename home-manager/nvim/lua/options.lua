vim.g.mapleader = ","
vim.g.maplocalleader = ","
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Skip built-in plugins and providers that are never used (faster startup)
for _, name in ipairs({
  "gzip",
  "tarPlugin",
  "zipPlugin",
  "tutor_mode_plugin",
  "2html_plugin",
  "remote_plugins",
}) do
  vim.g["loaded_" .. name] = 1
end
for _, name in ipairs({ "python3", "ruby", "perl", "node" }) do
  vim.g["loaded_" .. name .. "_provider"] = 0
end

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.cursorline = true
opt.termguicolors = true
opt.splitbelow = true
opt.splitright = true
opt.scrolloff = 8
opt.clipboard = "unnamedplus"
opt.undofile = true
opt.updatetime = 250
opt.completeopt = { "menu", "menuone", "noselect" }
opt.mouse = "a"
opt.wrap = true
opt.linebreak = true
opt.signcolumn = "yes"
opt.conceallevel = 0
opt.cmdheight = 0
opt.pumheight = 15
opt.swapfile = false
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"
opt.confirm = true

-- Show trailing whitespace (replaces mini.trailspace). Tabs stay invisible.
opt.list = true
opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }

-- Treesitter folding
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldenable = true

-- Floating cmdline and messages (Neovim 0.12 UI2)
pcall(function()
  require("vim._core.ui2").enable({
    enable = true,
    msg = {
      targets = {
        [""] = "msg",
        empty = "cmd",
        bufwrite = "msg",
        confirm = "cmd",
        emsg = "pager",
        echo = "msg",
        echomsg = "msg",
        echoerr = "pager",
        completion = "cmd",
        list_cmd = "pager",
        lua_error = "pager",
        lua_print = "msg",
        progress = "pager",
        rpc_error = "pager",
        quickfix = "msg",
        search_cmd = "cmd",
        search_count = "cmd",
        shell_cmd = "pager",
        shell_err = "pager",
        shell_out = "pager",
        shell_ret = "msg",
        undo = "msg",
        verbose = "pager",
        wildlist = "cmd",
        wmsg = "msg",
        typed_cmd = "cmd",
      },
      cmd = { height = 0.5 },
      dialog = { height = 0.5 },
      msg = { height = 0.3, timeout = 5000 },
      pager = { height = 0.5 },
    },
  })
end)

-- Theme VSCode
require("vscode").setup({
  style = "dark",
  transparent = false,
})
vim.cmd.colorscheme("vscode")

-- TODO / FIXME / HACK / NOTE colours. The captures come from the treesitter `comment`
-- parser (a keyword followed by a colon, e.g. `-- TODO: ...`), no plugin needed.
local comment_tags = {
  ["@comment.todo"] = "#569CD6",
  ["@comment.error"] = "#F44747",
  ["@comment.warning"] = "#DCDCAA",
  ["@comment.note"] = "#4EC9B0",
}
for group, bg in pairs(comment_tags) do
  vim.api.nvim_set_hl(0, group, { fg = "#1E1E1E", bg = bg, bold = true })
end
