local ok, blink = pcall(require, "blink.cmp")
if not ok then
  return
end

blink.setup({
  keymap = { preset = "super-tab" },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = false },
    menu = { border = "rounded" },
    ghost_text = { enabled = true },
  },
  sources = {
    default = { "lsp", "snippets", "path", "buffer" },
  },
  signature = { enabled = true },
})
