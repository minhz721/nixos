vim.o.laststatus = 3 -- one global statusline

local function setup_mod(name, opts)
  local ok, mod = pcall(require, "mini." .. name)
  if ok then
    mod.setup(opts or {})
  end
  return ok and mod or nil
end

local icons = setup_mod("icons")
if icons and type(icons.mock_nvim_web_devicons) == "function" then
  icons.mock_nvim_web_devicons()
end

setup_mod("statusline", {
  use_icons = true,
  set_vim_settings = false,
})
setup_mod("tabline")
