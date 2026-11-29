local sources = {
  default = { "lsp", "snippets", "path", "buffer" },
}

require("blink.cmp").setup({
  keymap = { preset = "super-tab" },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = true, auto_show_delay_ms = 50 },
    menu = { border = "rounded" },
    ghost_text = { enabled = true },
  },
  sources = sources,
  signature = { enabled = true },
})
