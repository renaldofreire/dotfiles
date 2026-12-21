return {
  -- Preview de markdown no browser via Deno (leve e rápido)
  {
    'toppair/peek.nvim',
    build = 'deno task --quiet build:fast',
    ft = 'markdown',
    keys = {
      {
        '<leader>mp',
        function()
          local peek = require('peek')
          if peek.is_open() then
            peek.close()
          else
            peek.open()
          end
        end,
        desc = '[M]arkdown [P]review toggle',
      },
    },
    opts = {
      auto_load = true,
      close_on_bdelete = true,
      syntax = true,
      theme = 'dark',
      update_on_change = true,
      app = 'browser',
      filetype = { 'markdown' },
      throttle_at = 200000,
      throttle_time = 'auto',
    },
  },

  -- Markdown: concealment, headings navigation, melhorias visuais
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = 'markdown',
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
    },
    opts = {
      heading = {
        enabled = true,
        sign = false,
        icons = { '# ', '## ', '### ', '#### ', '##### ', '###### ' },
      },
      code = {
        enabled = true,
        sign = false,
        style = 'full',
        left_pad = 1,
        right_pad = 1,
      },
      bullet = {
        enabled = true,
        icons = { '●', '○', '◆', '◇' },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = '☐ ' },
        checked = { icon = '☑ ' },
      },
      pipe_table = {
        enabled = true,
        style = 'full',
      },
    },
  },
}
