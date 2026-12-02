local map = vim.keymap.set

-- Keep diagnostics in the buffer/signcolumn instead of opening floating windows.
vim.diagnostic.config({
  virtual_text = { spacing = 2, source = "if_many" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "none", source = "if_many" },
})

if vim.fn.has("nvim-0.11") ~= 1 then
  vim.notify("This LSP configuration requires Neovim 0.11 or newer.", vim.log.levels.ERROR)
  return
end

-- Neovim's default `gr*` LSP maps (grn, gra, grr, gri, grt, grx) are GLOBAL, not
-- buffer-local. They must be removed globally, otherwise our `gr` waits for
-- `timeoutlen` to see whether another key follows.
for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
  for _, mode in ipairs({ "n", "x" }) do
    pcall(vim.keymap.del, mode, lhs)
  end
end

-- Use fzf-lua when available, otherwise fall back to the native LSP function.
local function pick(source, native)
  return function()
    local ok, fzf = pcall(require, "plugins.fzf-lua")
    if not (ok and fzf.run(source)) then
      native()
    end
  end
end

local group = vim.api.nvim_create_augroup("UserLspKeymaps", {
  clear = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local function nmap(lhs, rhs, desc)
      map("n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
    end

    -- Enable inlay hints by default if supported.
    if vim.lsp.inlay_hint and vim.lsp.inlay_hint.enable then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end

    nmap("gd", pick("lsp_definitions", vim.lsp.buf.definition), "Go to definition")
    nmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    nmap("gi", pick("lsp_implementations", vim.lsp.buf.implementation), "Go to implementation")
    nmap("gr", pick("lsp_references", vim.lsp.buf.references), "References")
    nmap("gy", pick("lsp_type_definitions", vim.lsp.buf.type_definition), "Go to type definition")

    nmap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    nmap("<leader>ca", vim.lsp.buf.code_action, "Code action")

    nmap("<leader>ih", function()
      local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
      vim.lsp.inlay_hint.enable(not enabled, { bufnr = ev.buf })
    end, "Toggle inlay hints")

    nmap("[d", function()
      vim.diagnostic.jump({ count = -1, float = false })
    end, "Previous diagnostic")

    nmap("]d", function()
      vim.diagnostic.jump({ count = 1, float = false })
    end, "Next diagnostic")
  end,
})

local rust_analyzer_settings = {
  ["rust-analyzer"] = {
    check = {
      command = "check",
    },
    cargo = {
      allFeatures = true,
      buildScripts = { enable = true },
    },
    procMacro = { enable = true },
    inlayHints = {
      bindingModeHints = { enable = true },
      closingBraceHints = { enable = true },
      closureReturnTypeHints = { enable = "with_block" },
      discriminantHints = { enable = "fieldless" },
      lifetimeElisionHints = { enable = "skip_trivial" },
      typeHints = { enable = true },
    },
  },
}

local servers = {
  vtsls = {
    cmd = { "vtsls", "--stdio" },
    filetypes = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
    },
    root_markers = {
      "tsconfig.json",
      "jsconfig.json",
      "package.json",
      ".git",
    },
    settings = {
      vtsls = { autoUseWorkspaceTsdk = true },
      typescript = {
        inlayHints = {
          parameterNames = { enabled = "all" },
          parameterTypes = { enabled = true },
          variableTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          enumMemberValues = { enabled = true },
        },
      },
      javascript = {
        inlayHints = {
          parameterNames = { enabled = "all" },
          parameterTypes = { enabled = true },
          variableTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          enumMemberValues = { enabled = true },
        },
      },
    },
  },

  biome = {
    cmd = { "biome", "lsp-proxy" },
    filetypes = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "json",
      "jsonc",
      "css",
    },
    root_markers = {
      "biome.json",
      "biome.jsonc",
    },
    workspace_required = true,
  },

  emmet_language_server = {
    cmd = { "emmet-language-server", "--stdio" },
    filetypes = {
      "html",
      "css",
      "javascriptreact",
      "typescriptreact",
    },
    init_options = {
      showAbbreviationSuggestions = true,
      showExpandedAbbreviation = "always",
      showSuggestionsAsSnippets = true,
      includeLanguages = {
        jsx = "javascriptreact",
        tsx = "typescriptreact",
      },
    },
  },

  ty = {
    cmd = { "ty", "server" },
    filetypes = { "python" },
    root_markers = {
      "pyproject.toml",
      "setup.py",
      "setup.cfg",
      ".git",
    },
  },

  ruff = {
    cmd = { "ruff", "server" },
    filetypes = { "python" },
    root_markers = {
      "pyproject.toml",
      "ruff.toml",
      ".ruff.toml",
      ".git",
    },
    on_attach = function(client)
      client.server_capabilities.hoverProvider = false
    end,
  },

  taplo = {
    cmd = { "taplo", "lsp", "stdio" },
    filetypes = { "toml" },
  },
}

vim.g.rustaceanvim = {
  server = {
    default_settings = rust_analyzer_settings,
  },
}

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end
