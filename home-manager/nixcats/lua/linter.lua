local ok, lint = pcall(require, "lint")
if not ok then
  return
end

lint.linters_by_ft = {
  python = { "ruff" },
  sh = { "shfmt" },
}

vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
  callback = function()
    local ft = vim.bo.filetype
    if lint.linters_by_ft[ft] and #lint.linters_by_ft[ft] > 0 then
      lint.try_lint()
    end
  end,
})
