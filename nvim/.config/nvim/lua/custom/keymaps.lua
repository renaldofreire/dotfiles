local map = vim.keymap.set

map('n', '<C-/>', 'gcc', { noremap = true, silent = true, desc = 'Comment line' })
map('v', '<C-/>', 'gc', { noremap = true, silent = true, desc = 'Comment selection' })

-- map('v', '<A-j>', ":m '>+1<CR>gv=gv", { silent = true, desc = 'Move selection down' })
-- map('v', '<A-k>', ":m '<-2<CR>gv=gv", { silent = true, desc = 'Move selection up' })
