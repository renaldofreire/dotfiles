local M = {}

-- Configuração do Catppuccin
local function setup_catppuccin(flavour)
  local ok, catppuccin = pcall(require, 'catppuccin')
  if not ok then return end

  catppuccin.setup {
    flavour = flavour or 'mocha',
    transparent_background = false,
    term_colors = true,
    integrations = {
      cmp = true,
      gitsigns = true,
      nvimtree = true,
      telescope = true,
      mason = true,
      which_key = true,
      blink_cmp = true,
    },
  }
end

-- Detecção automática baseada no horário (Padrão Set 1: Gruvbox)
local function get_default_theme()
  local hour = tonumber(os.date("%H"))
  if hour >= 8 and hour < 17 then
    return "gruvbox_light"
  else
    return "gruvbox_dark"
  end
end

function M.load(theme)
  theme = theme or get_default_theme()

  if theme == "latte" or theme == "mocha" then
    require("lazy").load({ plugins = { "catppuccin" } })
    setup_catppuccin(theme)
    vim.cmd.colorscheme("catppuccin-" .. theme)
  elseif theme == "gruvbox_light" then
    vim.o.background = "light"
    pcall(vim.cmd.colorscheme, "gruvbox")
  elseif theme == "gruvbox_dark" then
    vim.o.background = "dark"
    pcall(vim.cmd.colorscheme, "gruvbox")
  end
end

return M
