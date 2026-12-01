require("which-key").setup({
  preset = "classic",
  delay = 300,
  filter = function(mapping)
    if mapping.lhs and mapping.lhs:match("^z") then
      local keep = { za = true, zc = true, zo = true, zM = true, zR = true }
      return keep[mapping.lhs] == true
    end
    return true
  end,
  spec = {
    { "<leader>b", group = "Buffers" },
    { "<leader>c", group = "Code / Format" },
    { "<leader>f", group = "Find (fzf-lua)" },
    { "<leader>g", group = "Git" },
    { "<leader>p", group = "Session" },
    { "<leader>r", group = "Rename (LSP)" },
    { "<leader>R", group = "Rust" },
    { "<leader>s", group = "Search & Replace" },
    { "gs", group = "Surround" },
    { "z", group = "Fold" },
    { "za", desc = "Toggle fold" },
    { "zc", desc = "Close fold" },
    { "zo", desc = "Open fold" },
    { "zM", desc = "Close all folds" },
    { "zR", desc = "Open all folds" },
  },
})
