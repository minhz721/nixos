local map = vim.keymap.set

local ok_conform, conform = pcall(require, "conform")
if not ok_conform then
  return
end

local biome_cfg = vim.fn.expand("~/.config/biome")

conform.setup({
  format_on_save = {
    timeout_ms = 2000,
    lsp_format = "fallback",
  },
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
    biome = {
      args = function(_, ctx)
        local args = { "format", "--stdin-file-path", "$FILENAME" }
        if not vim.fs.root(ctx.filename, { "biome.json", "biome.jsonc" }) then
          vim.list_extend(args, { "--config-path", biome_cfg })
        end
        return args
      end,
    },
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
