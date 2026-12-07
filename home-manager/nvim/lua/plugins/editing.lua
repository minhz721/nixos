require("nvim-ts-autotag").setup({})

local ok_rd_setup, rd_setup = pcall(require, "rainbow-delimiters.setup")
if ok_rd_setup then
  local ok_rd, rd = pcall(require, "rainbow-delimiters")
  if ok_rd then
    -- The documented entry point is `require("rainbow-delimiters.setup").setup(opts)`.
    local setup_rd = type(rd_setup) == "function" and rd_setup or rd_setup.setup
    setup_rd({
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
