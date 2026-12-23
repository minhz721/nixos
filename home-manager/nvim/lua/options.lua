-- Basic settings
vim.g.mapleader = ","
vim.g.maplocalleader = ","

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.title = true
opt.wrap = true
opt.linebreak = true
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.smoothscroll = true -- scroll wrapped lines line by line (wrap is on)

-- Indentation
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true
opt.shiftround = true

-- Search settings
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"

-- Visual settings
opt.termguicolors = true
opt.signcolumn = "yes"
opt.showmode = false
opt.pumheight = 15
opt.pumblend = 10
opt.conceallevel = 0
opt.synmaxcol = 300 -- regex syntax stops colouring very long lines (no effect on Treesitter)

-- Native float / popup borders (winborder: 0.11+, pumborder: 0.12+).
vim.o.winborder = "rounded"
if vim.fn.exists("&pumborder") == 1 then
  vim.o.pumborder = "rounded"
end

-- Completion
opt.completeopt = {
  "menu",
  "menuone",
  "noselect",
}

-- File handling
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 250

-- Behavior settings
opt.mouse = "a"
opt.confirm = true
opt.shortmess:append("sI") -- no "search hit BOTTOM" messages and no intro screen

opt.timeoutlen = 400
opt.ttimeoutlen = 10

opt.wildmode = {
  "longest:full",
  "full",
}

opt.wildignore:append({
  "*/node_modules/*",
  "*/.git/*",
  "*/target/*",
  "*.o",
  "*.obj",
  "*.pyc",
  "*.class",
  "*.jar",
})

-- Folding settings (Treesitter)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Split behavior
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.equalalways = true

-- List characters
opt.list = true
opt.listchars = {
  tab = "  ",
  trail = "·",
  nbsp = "␣",
}

-- Diff
opt.fillchars:append({
  diff = "╱",
})

opt.diffopt:append("linematch:60")

-- Built-in plugins
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_matchit = 1
-- Neovim 0.13 ships its own directory browser (dir.lua); nvim-tree owns directories here.
vim.g.loaded_nvim_dir_plugin = 1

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

-- Providers
for _, name in ipairs({
  "python3",
  "ruby",
  "perl",
  "node",
}) do
  vim.g["loaded_" .. name .. "_provider"] = 0
end

-- UI2 (experimental). In 0.13 the message timeout is a 'messagesopt' item, not a ui2 option.
pcall(function()
  vim.opt.messagesopt:append("timeout:5000")
end)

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
        progress = "msg", -- 0.13: :write and completion messages are progress events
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
      dialog = { height = 0.5 },
      msg = { height = 0.3 },
      pager = { height = 0.5 },
    },
  })
end)

-- Theme: VSCode
require("vscode").setup({
  style = "dark",
  transparent = false,
})

vim.cmd.colorscheme("vscode")

-- TODO / FIXME / HACK / NOTE highlights
local comment_tags = {
  ["@comment.todo"] = "#569CD6",
  ["@comment.error"] = "#F44747",
  ["@comment.warning"] = "#DCDCAA",
  ["@comment.note"] = "#4EC9B0",
}

local function set_comment_highlights()
  for group, bg in pairs(comment_tags) do
    vim.api.nvim_set_hl(0, group, {
      fg = "#1E1E1E",
      bg = bg,
      bold = true,
    })
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = set_comment_highlights,
})

set_comment_highlights()
