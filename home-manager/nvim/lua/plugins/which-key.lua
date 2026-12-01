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
    { "<leader>f", group = "Find (Snacks)" },
    { "<leader>n", group = "Notifications" },
    { "<leader>g", group = "Git" },
    { "<leader>c", group = "Code" },
    { "<leader>p", group = "Session" },
    { "<leader>R", group = "Rust" },
    { "<leader>b", group = "Buffer" },
    { "<leader>t", group = "Toggle" },
    { "<leader>s", group = "Search / Replace" },
    { "gs", group = "Surround" },
    { "z", group = "Fold" },
    { "za", desc = "Toggle fold" },
    { "zc", desc = "Close fold" },
    { "zo", desc = "Open fold" },
    { "zM", desc = "Close all folds" },
    { "zR", desc = "Open all folds" },
  },
})
