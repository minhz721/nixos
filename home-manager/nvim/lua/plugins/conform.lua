local map = vim.keymap.set

local ok_conform, conform = pcall(require, "conform")
if not ok_conform then
  return
end

-- Projects that use Prettier: do not let Biome reformat them on save.
local prettier_markers = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
}

local biome_filetypes = {
  javascript = true,
  javascriptreact = true,
  typescript = true,
  typescriptreact = true,
  json = true,
  jsonc = true,
  css = true,
  html = true,
  yaml = true,
}

conform.setup({
  format_on_save = function(buf)
    if biome_filetypes[vim.bo[buf].filetype] and vim.fs.root(buf, prettier_markers) then
      return
    end
    return { timeout_ms = 2000, lsp_format = "fallback" }
  end,
  formatters_by_ft = {
    javascript = { "biome" },
    javascriptreact = { "biome" },
    typescript = { "biome" },
    typescriptreact = { "biome" },
    json = { "biome" },
    jsonc = { "biome" },
    css = { "biome" },
    html = { "biome" },
    yaml = { "biome" },
    nix = { "nixfmt" },
    lua = { "stylua" },
    python = { "ruff_organize_imports", "ruff_format" },
    rust = { "rustfmt" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    fish = { "fish_indent" },
    toml = { "taplo" },
  },
  formatters = {
    stylua = {
      prepend_args = {
        "--indent-type",
        "Spaces",
        "--indent-width",
        "2",
      },
    },
    shfmt = { prepend_args = { "-i", "0" } },
  },
})

map({ "n", "x" }, "<leader>cf", function()
  conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
