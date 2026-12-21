local opt = vim.opt

-- [[ Números e Linhas ]]
opt.number = true
opt.relativenumber = true
opt.cursorline = true

-- [[ Interface e Feedback ]]
opt.showmode = false
opt.termguicolors = true
opt.signcolumn = 'yes'
opt.updatetime = 250
opt.timeoutlen = 300
opt.scrolloff = 10

-- [[ Performance ]]
opt.synmaxcol = 240        -- Limita syntax highlight em linhas muito longas
opt.redrawtime = 1500      -- Timeout para redraw de syntax (ms)

-- [[ Busca e Edição ]]
opt.ignorecase = true
opt.smartcase = true
opt.undofile = true
opt.breakindent = true
opt.inccommand = 'split'

-- [[ Janelas ]]
opt.splitright = true
opt.splitbelow = true

-- [[ Caracteres Invisíveis ]]
opt.list = true
opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- [[ Clipboard ]]
vim.schedule(function()
  opt.clipboard = 'unnamedplus'
end)

-- [[ Folding (performance) ]]
opt.foldmethod = 'expr'
opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true
