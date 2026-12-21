-- Desabilita parsers do sistema que conflitam com o Neovim v0.12
vim.opt.runtimepath:remove("/usr/share/nvim/runtime/parser")
-- Habilita o loader experimental para cache de bytecode (Melhora performance no startup)
if vim.loader then
  vim.loader.enable()
end

-- Define líderes antes dos plugins
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false

-- Desabilita providers desnecessários (LSP/DAP substituem)
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- Carrega as opções consolidadas
require('custom.options')

-- [[ Keymaps ]]
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- [[ Autocommands ]]
vim.opt.spelllang = { 'en_us', 'pt_br' }
local spell_types = { markdown = true, text = true, gitcommit = true, tex = true, plaintex = true }
vim.api.nvim_create_autocmd({ 'FileType', 'BufWinEnter' }, {
  desc = 'Ativa a revisão ortográfica em documentos e mensagens de commit',
  group = vim.api.nvim_create_augroup('custom-spell', { clear = true }),
  callback = function(event)
    if event.buf == vim.api.nvim_get_current_buf() then
      vim.opt_local.spell = spell_types[vim.bo.filetype] == true
    end
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- [[ Plugin Manager ]]
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

-- [[ Plugins ]]
require('lazy').setup({
  { 'NMAC427/guess-indent.nvim', event = 'BufReadPre', opts = {} },

  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      delay = 0,
      icons = {
        mappings = vim.g.have_nerd_font,
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ', Down = '<Down> ', Left = '<Left> ', Right = '<Right> ',
          C = '<C-…> ', M = '<M-…> ', D = '<D-…> ', S = '<S-…> ',
          CR = '<CR> ', Esc = '<Esc> ', Tab = '<Tab> ',
        },
      },
      spec = {
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
      },
    },
  },

  {
    'nvim-telescope/telescope.nvim',
    event = 'VeryLazy', -- Lazy load UI components
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      'nvim-telescope/telescope-ui-select.nvim',
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      require('telescope').setup {
        defaults = {
          file_ignore_patterns = { "node_modules", ".git/", "%.lock", "__pycache__", "%.pyc", "venv", ".venv" },
          vimgrep_arguments = {
            'rg', '--color=never', '--no-heading', '--with-filename', '--line-number', '--column', '--smart-case',
            '--hidden', '--glob', '!.git/*',
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })
    end,
  },

  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },

  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    event = { 'BufReadPost', 'BufNewFile', 'InsertEnter' }, -- Deferred: não em BufReadPre
    dependencies = {
      { 'mason-org/mason.nvim', cmd = 'Mason', config = true },
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
          map('gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols')
          map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')
          map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

          -- Document highlight - only enable for clients that support it
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            -- Clean up highlight autocmds when LSP detaches
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end
        end,
      })

      local capabilities = require('blink.cmp').get_lsp_capabilities()
      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              completion = { callSnippet = 'Replace' },
              workspace = { checkThirdParty = false },
              telemetry = { enable = false },
            },
          },
        },
        pyright = {
          settings = {
            python = {
              analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = 'workspace',
              },
            },
          },
        },
        marksman = {}, -- Markdown LSP
      }

      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, { 'stylua', 'black', 'ruff', 'debugpy', 'markdownlint' })

      require('mason-tool-installer').setup { ensure_installed = ensure_installed }
      require('mason-lspconfig').setup {
        handlers = {
          function(server_name)
            local server = servers[server_name] or {}
            server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
            require('lspconfig')[server_name].setup(server)
          end,
        },
      }
    end,
  },

  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = {
        timeout_ms = 500,
        lsp_format = 'fallback',
      },
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'black' },
        markdown = { 'mdformat' },
      },
    },
  },

  {
    'saghen/blink.cmp',
    event = 'InsertEnter',
    version = '1.*',
    dependencies = {
      { 'L3MON4D3/LuaSnip', version = '2.*' },
    },
    opts = {
      keymap = { preset = 'default' },
      appearance = { nerd_font_variant = 'mono' },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 500 },
        menu = { auto_show = true },
        ghost_text = { enabled = true },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = {
          lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
        },
      },
      snippets = { preset = 'luasnip' },
      signature = { enabled = true },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
    },
  },

  {
    'folke/todo-comments.nvim',
    event = 'VeryLazy', -- Was BufReadPost
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false }
  },

  {
    'echasnovski/mini.nvim',
    event = 'VeryLazy',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.surround').setup()
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }
      statusline.section_location = function()
        return '%2l:%-2v'
      end
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'master',
    build = ':TSUpdate',
    event = { 'BufReadPost', 'BufNewFile' },
    main = 'nvim-treesitter.configs',
    opts = {
      ensure_installed = { 'lua', 'luadoc', 'markdown', 'markdown_inline', 'vim', 'vimdoc', 'python' },
      auto_install = false,
      sync_install = false,
      highlight = { enable = true, additional_vim_regex_highlighting = false },
      indent = { enable = true },
      incremental_selection = {
        enable = true,
        keymaps = {
          init_selection = '<C-space>',
          node_incremental = '<C-space>',
          scope_incremental = false,
          node_decremental = '<bs>',
        },
      },
    },
  },

  { import = 'custom.plugins' },
  { import = 'kickstart.plugins' },
}, {
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘', config = '🛠', event = '📅', ft = '📂', init = '⚙', keys = '🗝',
      plugin = '🔌', runtime = '💻', require = '🌙', source = '📄', start = '🚀', task = '📌', lazy = '💤 ',
    },
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip", "matchit", "matchparen", "netrwPlugin", "tarPlugin", "tohtml", "tutor", "zipPlugin",
      },
    },
    reset_packpath = true,
  },
  checker = {
    enabled = true,
    notify = false,
    frequency = 86400,
  },
  change_detection = {
    enabled = true,
    notify = false,
  },
})

pcall(require, 'custom.keymaps')
pcall(require, 'custom.recol')

-- Start RPC server for theme switching
if vim.env.XDG_RUNTIME_DIR then
  pcall(vim.fn.serverstart, vim.env.XDG_RUNTIME_DIR .. '/nvim.pipe')
end

-- recol:start
-- Dracula+
local function applyRecolTheme()
    vim.cmd("highlight clear")
    if vim.fn.has("syntax_on") then vim.cmd("syntax reset") end
    local P = {
        black   = { "#21222c", "#545454" },
        red     = { "#ff5555", "#ff6e6e" },
        green   = { "#50fa7b", "#69ff94" },
        yellow  = { "#ffcb6b", "#ffcb6b" },
        blue    = { "#82aaff", "#d6acff" },
        magenta = { "#c792ea", "#ff92df" },
        cyan    = { "#8be9fd", "#a4ffff" },
        white   = { "#f8f8f2", "#f8f8f2" },
        orange  = { "#ff9764", "#ffa070" },
        pink    = { "#d88379", "#dc918a" },
        bg = { "#161616", "#212121", "#303030", "#414141", "#616161" },
        fg = { "#e9e9e3", "#f8f8f2", "#c0c0bb", "#8f8f8c" },
        sel = { "#424241", "#404142" },
        cur = { "#eceff4", "#282828" },
        comment = "#a2a29e",
        diff = {
            add = "#398e4e",
            del = "#903b3b",
            change = "#526690",
            txt = "#634e71",
        }
    }
    for group, opts in pairs({
        Normal             = { bg = P.bg[2], fg = P.fg[2] },
        NormalNC           = "Normal",
        NormalFloat        = { bg = P.bg[1], fg = P.fg[2] },
        FloatBorder        = { bg = P.bg[1], fg = P.fg[4] },
        FloatTitle         = { bg = P.bg[1], fg = P.blue[2], bold = true },
        FloatFooter        = { bg = P.bg[1], fg = P.fg[4] },
        FloatShadow        = { bg = P.black[1], blend = 80 },
        FloatShadowThrough = { bg = P.black[1], blend = 100 },
        Directory          = { fg = P.blue[1] },
        EndOfBuffer        = { fg = P.bg[2] },
        NonText            = { fg = P.comment },

        Cursor        = { bg = P.cur[1], fg = P.cur[2] },
        lCursor       = { bg = P.cyan[1], fg = P.cur[2] },
        CursorIM      = { bg = P.magenta[1], fg = P.cur[2] },
        TermCursor    = { bg = P.cur[1], fg = P.cur[2] },
        CursorLine    = { bg = P.bg[3] },
        CursorColumn  = "CursorColumn",
        Visual        = { bg = P.sel[1] },
        VisualNOS     = { bg = P.sel[2] },
        MatchParen    = { fg = P.orange[1], bg = P.bg[4], bold = true },
        MCursor       = { bg = P.pink[1], fg = P.cur[2] },
        MCursorVisual = { bg = P.sel[2] },

        LineNr         = { fg = P.fg[4] },
        LineNrAbove    = "LineNr",
        LineNrBelow    = "LineNr",
        CursorLineNr   = { fg = P.cur[1], bg = P.bg[3], bold = true },
        SignColumn     = { bg = P.bg[2], fg = P.fg[4] },
        FoldColumn     = { bg = P.bg[2], fg = P.fg[4] },
        CursorLineSign = { bg = P.bg[3] },
        CursorLineFold = { bg = P.bg[3], fg = P.fg[3] },

        WinSeparator = { fg = P.bg[5] },
        WinBar       = { fg = P.fg[2], bg = P.bg[2] },
        WinBarNC     = { fg = P.fg[4], bg = P.bg[1] },
        TabLine      = { fg = P.fg[3], bg = P.bg[3] },
        TabLineSel   = { fg = P.cur[1], bg = P.bg[2], bold = true },
        TabLineFill  = { bg = P.bg[1] },

        Search     = { bg = P.diff.txt, fg = P.fg[1] },
        CurSearch  = { bg = P.yellow[1], fg = P.cur[2], bold = true },
        IncSearch  = { bg = P.orange[1], fg = P.cur[2], bold = true },
        Substitute = { bg = P.red[1], fg = P.fg[1], bold = true },

        Pmenu                = { bg = P.bg[3], fg = P.fg[2] },
        PmenuSel             = { bg = P.bg[5], fg = P.fg[1], bold = true },
        PmenuMatch           = { fg = P.blue[2], bold = true },
        PmenuMatchSel        = { fg = P.yellow[2], bold = true },
        PmenuKind            = { fg = P.magenta[1] },
        PmenuKindSel         = { fg = P.magenta[2], bold = true },
        PmenuExtra           = { fg = P.fg[4] },
        PmenuExtraSel        = { fg = P.fg[3] },
        PmenuBorder          = { bg = P.bg[3], fg = P.fg[4] },
        PmenuSbar            = { bg = P.bg[4] },
        PmenuThumb           = { bg = P.fg[4] },
        PmenuShadow          = { bg = P.black[1], blend = 80 },
        PmenuShadowThrough   = { bg = P.black[1], blend = 100 },
        ComplMatchIns        = { fg = P.fg[3] },
        PreInsert            = { fg = P.fg[3], bg = P.bg[4] },
        ComplHint            = { fg = P.comment, italic = true },
        ComplHintMore        = { fg = P.fg[4], italic = true },
        WildMenu             = { bg = P.bg[5], fg = P.fg[1], bold = true },
        SnippetTabstop       = { bg = P.bg[4] },
        SnippetTabstopActive = { bg = P.diff.change, fg = P.fg[1] },

        SpellBad   = { undercurl = true, sp = P.red[1] },
        SpellCap   = { undercurl = true, sp = P.yellow[1] },
        SpellLocal = { underdotted = true, sp = P.cyan[1] },
        SpellRare  = { underdotted = true, sp = P.magenta[1] },

        MsgArea      = { bg = P.bg[2], fg = P.fg[2] },
        MsgSeparator = { bg = P.bg[3], fg = P.bg[5] },
        OkMsg        = { fg = P.green[1] },
        Question     = { fg = P.blue[1], bold = true },
        MoreMsg      = { fg = P.cyan[1], bold = true },
        ModeMsg      = { fg = P.yellow[1], bold = true },
        WarningMsg   = { fg = P.yellow[1] },
        ErrorMsg     = { fg = P.red[1], bold = true },
        StdoutMsg    = { fg = P.fg[2] },
        StderrMsg    = { fg = P.red[2] },

        DiffAdd     = { bg = P.diff.add },
        DiffChange  = { bg = P.diff.change },
        DiffDelete  = { bg = P.diff.del },
        DiffText    = { bg = P.diff.txt, bold = true },
        DiffTextAdd = { bg = P.diff.add, bold = true },

        Folded       = { bg = P.bg[3], fg = P.fg[3], italic = true },
        QuickFixLine = { bg = P.sel[2], fg = P.yellow[2], bold = true },

        StatusLine       = { bg = P.bg[3], fg = P.fg[2] },
        StatusLineNC     = { bg = P.bg[1], fg = P.fg[4] },
        StatusLineTerm   = { bg = P.bg[3], fg = P.green[1] },
        StatusLineTermNC = { bg = P.bg[1], fg = P.fg[4] },
        StatusLineRemote = { bg = P.bg[3], fg = P.orange[1], bold = true },
        Title            = { fg = P.blue[1], bold = true },

        Menu      = { bg = P.bg[3], fg = P.fg[2] },
        Scrollbar = { bg = P.bg[3], fg = P.fg[4] },
        Tooltip   = { bg = P.bg[3], fg = P.fg[2] },

        ColorColumn = { bg = P.bg[3] },
        SpecialKey  = { fg = P.cyan[1] },
        Whitespace  = { fg = P.bg[5] },

        Comment        = { fg = P.comment },
        SpecialComment = { fg = P.cyan[2] },
        Constant       = { fg = P.orange[1] },
        String         = { fg = P.green[1] },
        Character      = { fg = P.green[2] },
        Number         = "Constant",
        Float          = "Constant",
        Boolean        = "Constant",
        Regexp         = { fg = P.cyan[2] },
        Identifier     = { fg = P.fg[2] },
        Function       = { fg = P.blue[1] },
        Statement      = { fg = P.magenta[1] },
        Conditional    = { fg = P.magenta[1] },
        Repeat         = { fg = P.magenta[1] },
        Label          = { fg = P.magenta[2] },
        Keyword        = { fg = P.magenta[1] },
        Exception      = { fg = P.pink[1] },
        Operator       = { fg = P.fg[3] },
        PreProc        = { fg = P.pink[1] },
        Include        = { fg = P.red[1] },
        Define         = { fg = P.pink[1] },
        Macro          = { fg = P.pink[2] },
        PreCondit      = { fg = P.pink[1] },
        Type           = { fg = P.yellow[1] },
        StorageClass   = { fg = P.magenta[2] },
        Structure      = { fg = P.yellow[1] },
        Typedef        = { fg = P.yellow[1] },
        Special        = { fg = P.cyan[1] },
        SpecialChar    = { fg = P.yellow[2], bold = true },
        Tag            = { fg = P.blue[2] },
        Delimiter      = { fg = P.fg[3] },
        Debug          = { fg = P.orange[1] },
        Underlined     = { fg = P.blue[1], underline = true },
        Bold           = { bold = true },
        Italic         = { italic = true },
        BoldItalic     = { bold = true, italic = true },
        Dimmed         = { fg = P.fg[4] },
        Ignore         = { fg = P.bg[2] },
        Error          = { fg = P.red[1] },
        Todo           = { bg = P.yellow[1], fg = P.black[1], bold = true },
        Added          = { fg = P.green[1] },
        Changed        = { fg = P.blue[1] },
        Removed        = { fg = P.red[1] },

        healthError   = { fg = P.red[1] },
        healthSuccess = { fg = P.green[1] },
        healthWarning = { fg = P.yellow[1] },

        DiagnosticError = { fg = P.red[1] },
        DiagnosticWarn  = { fg = P.yellow[1] },
        DiagnosticInfo  = { fg = P.blue[1] },
        DiagnosticHint  = { fg = P.cyan[1] },
        DiagnosticOk    = { fg = P.green[1] },

        ["@variable"]                   = { fg = P.fg[2] },
        ["@variable.builtin"]           = { fg = P.red[1] },
        ["@variable.parameter"]         = { fg = P.fg[2] },
        ["@variable.parameter.builtin"] = { fg = P.red[1] },
        ["@variable.member"]            = { fg = P.blue[2] },
        ["@constant"]                   = "Constant",
        ["@constant.builtin"]           = "Constant",
        ["@constant.macro"]             = { fg = P.pink[2] },
        ["@module"]                     = { fg = P.cyan[2] },
        ["@module.builtin"]             = { fg = P.cyan[1] },
        ["@label"]                      = { fg = P.magenta[2] },
        ["@string"]                     = { fg = P.green[1] },
        ["@string.documentation"]       = { fg = P.green[2] },
        ["@string.regexp"]              = "Regexp",
        ["@string.escape"]              = "SpecialChar",
        ["@string.special"]             = "Special",
        ["@string.special.symbol"]      = { fg = P.magenta[1] },
        ["@string.special.url"]         = { fg = P.blue[1], underline = true },
        ["@string.special.path"]        = { fg = P.blue[2] },
        ["@character.special"]          = { fg = P.cyan[2] },
        ["@character"]                  = "Character",
        ["@boolean"]                    = "Boolean",
        ["@number"]                     = "Number",
        ["@number.float"]               = "Float",
        ["@type"]                       = "Type",
        ["@type.builtin"]               = { fg = P.cyan[2] },
        ["@type.definition"]            = "Typedef",
        ["@attribute"]                  = { fg = P.pink[2] },
        ["@attribute.builtin"]          = { fg = P.pink[1] },
        ["@property"]                   = { fg = P.blue[2] },
        ["@function"]                   = "Function",
        ["@function.builtin"]           = { fg = P.red[1] },
        ["@function.call"]              = "Function",
        ["@function.macro"]             = { fg = P.red[1] },
        ["@function.method"]            = "Function",
        ["@function.method.call"]       = "Function",
        ["@constructor"]                = { fg = P.cyan[1] },
        ["@operator"]                   = "Operator",

        ["@keyword"]                     = "Keyword",
        ["@keyword.coroutine"]           = "Keyword",
        ["@keyword.function"]            = "Keyword",
        ["@keyword.operator"]            = "Operator",
        ["@keyword.import"]              = "Include",
        ["@keyword.type"]                = "Keyword",
        ["@keyword.modifier"]            = "Keyword",
        ["@keyword.repeat"]              = "Repeat",
        ["@keyword.return"]              = { fg = P.red[1] },
        ["@keyword.debug"]               = "Debug",
        ["@keyword.exception"]           = "Exception",
        ["@keyword.conditional"]         = "Conditional",
        ["@keyword.conditional.ternary"] = { fg = P.cyan[1] },
        ["@keyword.directive"]           = "PreProc",
        ["@keyword.directive.define"]    = "Define",

        ["@punctuation.delimiter"] = "Delimiter",
        ["@punctuation.bracket"]   = { fg = P.fg[3] },
        ["@punctuation.special"]   = { fg = P.cyan[2] },

        ["@comment"]               = "Comment",
        ["@comment.documentation"] = { fg = P.comment },
        ["@comment.error"]         = { bg = P.red[1], fg = P.black[1], bold = true },
        ["@comment.warning"]       = { bg = P.yellow[1], fg = P.black[1], bold = true },
        ["@comment.todo"]          = "Todo",
        ["@comment.note"]          = { bg = P.blue[1], fg = P.black[1], bold = true },

        ["@markup.strong"]         = { fg = P.red[1], bold = true },
        ["@markup.italic"]         = { italic = true },
        ["@markup.strikethrough"]  = { strikethrough = true },
        ["@markup.underline"]      = { underline = true },
        ["@markup.heading"]        = { fg = P.blue[1], bold = true },
        ["@markup.quote"]          = { fg = P.fg[3] },
        ["@markup.math"]           = { fg = P.cyan[2] },
        ["@markup.link"]           = { fg = P.magenta[1] },
        ["@markup.link.label"]     = { fg = P.blue[2] },
        ["@markup.link.url"]       = { fg = P.magenta[2], underline = true },
        ["@markup.raw"]            = { fg = P.green[2], bg = P.bg[3] },
        ["@markup.raw.block"]      = { fg = P.fg[2] },
        ["@markup.list"]           = { fg = P.cyan[2] },
        ["@markup.list.checked"]   = { fg = P.green[1] },
        ["@markup.list.unchecked"] = { fg = P.fg[4] },

        ["@diff.plus"]     = { fg = P.green[1] },
        ["@diff.minus"]    = { fg = P.red[1] },
        ["@diff.delta"]    = { fg = P.blue[1] },
        ["@tag"]           = { fg = P.red[1] },
        ["@tag.builtin"]   = { fg = P.red[1] },
        ["@tag.attribute"] = { fg = P.orange[2] },
        ["@tag.delimiter"] = { fg = P.fg[3] },

        ["@constructor.lua"]      = { fg = P.fg[3] },
        ["@field.rust"]           = { fg = P.fg[3] },
        ["@label.json"]           = "@property",
        ["@variable.member.yaml"] = "@property",

        ["@lsp.type.comment"]      = {},
        ["@lsp.type.keyword"]      = {},
        ["@lsp.type.modifier"]     = {},
        ["@lsp.type.number"]       = {},
        ["@lsp.type.operator"]     = {},
        ["@lsp.type.regexp"]       = {},
        ["@lsp.type.string"]       = {},
        ["@lsp.type.variable"]     = {},
        ["@lsp.type.namespace.go"] = {},

        ["@lsp.type.interface"]                  = { fg = P.red[1] },
        ["@lsp.type.boolean"]                    = "@boolean",
        ["@lsp.type.builtinConstant"]            = "@constant.builtin",
        ["@lsp.type.generic"]                    = "@type",
        ["@lsp.type.builtinType"]                = "@type.builtin",
        ["@lsp.type.enum"]                       = "@type",
        ["@lsp.type.enumMember"]                 = "@constant",
        ["@lsp.type.escapeSequence"]             = "@string.escape",
        ["@lsp.type.formatSpecifier"]            = "@punctuation.special",
        ["@lsp.type.namespace"]                  = "@module",
        ["@lsp.type.parameter"]                  = "@parameter",
        ["@lsp.type.property"]                   = "@property",
        ["@lsp.type.selfKeyword"]                = "@variable.builtin",
        ["@lsp.type.typeAlias"]                  = "@type.definition",
        ["@lsp.type.unresolvedReference"]        = "@error",
        ["@lsp.typemod.function.defaultLibrary"] = "@function.builtin",
        ["@lsp.typemod.function.builtin"]        = "@function.builtin",

        ["@lsp.type.selfParameter.python"] = "@variable.builtin",
        ["@lsp.type.clsParameter.python"]  = "@variable.builtin",

        ["@lsp.type.table.toml"]          = "@property",
        ["@lsp.type.key.toml"]            = "@property",
        ["@lsp.type.boolean.toml"]        = "Boolean",
        ["@lsp.type.offsetDateTime.toml"] = "Special",
        ["@lsp.type.localDateTime.toml"]  = "Special",
        ["@lsp.type.localDate.toml"]      = "Special",
        ["@lsp.type.localTime.toml"]      = "Special",
    }) do
        if type(opts) == "string" then
            opts = { link = opts }
        end
        vim.api.nvim_set_hl(0, group, opts)
    end
end
applyRecolTheme()
-- recol:end
