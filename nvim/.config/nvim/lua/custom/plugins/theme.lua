return {
  -- Plugin Catppuccin
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = true,
  },

  -- Plugin Gruvbox
  {
    'ellisonleao/gruvbox.nvim',
    lazy = false,
    priority = 1000,
    opts = {
      transparent_mode = false,
      contrast = "hard", -- Gruvbox dark "bem forte" como solicitado
    },
    config = function(_, opts)
      require('gruvbox').setup(opts)

      local theming = require 'custom.theming'
      theming.load() -- Carrega o padrão baseado na hora

      -- Comando unificado :Theme [gruvbox_light | gruvbox_dark | latte | mocha]
      vim.api.nvim_create_user_command('Theme', function(opts)
        theming.load(opts.args)
      end, {
        nargs = 1,
        complete = function()
          return { "gruvbox_light", "gruvbox_dark", "latte", "mocha" }
        end
      })

      -- Atalhos de compatibilidade
      vim.api.nvim_create_user_command('Day1', function() theming.load('gruvbox_light') end, {})
      vim.api.nvim_create_user_command('Night1', function() theming.load('gruvbox_dark') end, {})
      vim.api.nvim_create_user_command('Day2', function() theming.load('latte') end, {})
      vim.api.nvim_create_user_command('Night2', function() theming.load('mocha') end, {})
    end,
  },
}
