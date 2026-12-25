local rust_loaded = false

local function ensure_rustaceanvim()
  if rust_loaded then
    return
  end
  rust_loaded = true
  pcall(vim.cmd.packadd, "rustaceanvim")
end

-- Load rustaceanvim BEFORE FileType fires so its ftplugin attaches LSP on the first .rs file
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  pattern = "*.rs",
  once = true,
  callback = ensure_rustaceanvim,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",
  callback = function(args)
    ensure_rustaceanvim()
    -- :RustLsp is created when rust-analyzer attaches, so it is only looked up on keypress.
    local function m(lhs, sub, desc)
      vim.keymap.set("n", lhs, function()
        vim.cmd.RustLsp({ sub })
      end, { buffer = args.buf, desc = desc })
    end
    m("<leader>Rr", "runnables", "Rust: runnables")
    m("<leader>Rt", "testables", "Rust: testables")
    m("<leader>Rm", "expandMacro", "Rust: expand macro")
    m("<leader>Re", "explainError", "Rust: explain error")
    m("<leader>Rc", "openCargo", "Rust: open Cargo.toml")
    m("<leader>Rp", "parentModule", "Rust: parent module")
    m("<leader>Rj", "joinLines", "Rust: join lines")
  end,
})

vim.api.nvim_create_autocmd("BufRead", {
  pattern = "Cargo.toml",
  once = true,
  callback = function()
    pcall(vim.cmd.packadd, "crates.nvim")
    local ok, crates = pcall(require, "crates")
    if ok then
      crates.setup({
        lsp = { enabled = true, actions = true, completion = true, hover = false },
      })
    end
  end,
})
