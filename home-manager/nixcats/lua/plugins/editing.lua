local map = vim.keymap.set

require("nvim-ts-autotag").setup({})

local ok_tsc, tsc = pcall(require, "ts-comments")
if ok_tsc then
  tsc.setup({})
end

local ok_todo, todo = pcall(require, "todo-comments")
if ok_todo then
  todo.setup({
    highlight = { multiline = true },
    search = { command = "rg" },
  })

  map("n", "]t", function()
    todo.jump_next()
  end, { desc = "Next TODO comment" })
  map("n", "[t", function()
    todo.jump_prev()
  end, { desc = "Previous TODO comment" })
end

local ok_rd_setup, rd_setup = pcall(require, "rainbow-delimiters.setup")
if ok_rd_setup then
  local ok_rd, rd = pcall(require, "rainbow-delimiters")
  if ok_rd then
    rd_setup({
      strategy = {
        [""] = function()
          -- Disabled for very large files
          if vim.fn.line("$") > 10000 then
            return nil
          end
          return rd.strategy["global"]
        end,
        vim = rd.strategy["local"],
      },
      query = {
        [""] = "rainbow-delimiters",
        lua = "rainbow-blocks",
      },
      priority = {
        [""] = 110,
        lua = 210,
      },
      highlight = {
        "RainbowDelimiterRed",
        "RainbowDelimiterYellow",
        "RainbowDelimiterBlue",
        "RainbowDelimiterOrange",
        "RainbowDelimiterGreen",
        "RainbowDelimiterViolet",
        "RainbowDelimiterCyan",
      },
    })
  end
end
