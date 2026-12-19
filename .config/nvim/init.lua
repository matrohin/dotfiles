local home = vim.fn.expand("~")

vim.g.mapleader = ";"

-- Appearance

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.ruler = true -- show columns
vim.opt.showcmd = true
vim.opt.mouse = 'a'
vim.opt.belloff = 'all'
vim.opt.swapfile = false

vim.opt.list = true -- enable showing listchars
vim.opt.listchars = { tab = '  ', trail = '~' } -- show trailing whitespace and tabs


--- Search ---

vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.keymap.set('n', '<esc>', ':noh<return><esc>')
vim.keymap.set('v', '//', 'y/<C-R>"<CR>')


--- Coding ---

local set_tab_size = function(param)
  vim.opt.tabstop = param
  vim.opt.shiftwidth = param
  vim.opt.softtabstop = param
end

set_tab_size(2)
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.cino = 'N-s' -- don't indent namespaces

vim.opt.wildmenu = true -- suggestion popup
vim.opt.wildmode = {'longest','list','full'}

-- permanent undo
vim.opt.undodir = home .. '/.vimdid'
vim.opt.undofile = true

-- copy to a system CLIPBOARD register (:help quoteplus)
vim.keymap.set({ 'n', 'v' }, '<leader>y', '"+y')
vim.keymap.set({ 'n', 'v' }, '<leader>p', '"+p')

--- Marks ---
vim.keymap.set('n', '<leader>m', ':delm ')

--- Go to definition / Go back ---
-- Regenerate tags on :make or <leader>S
local ctags_running = false
local function run_ctags()
  if ctags_running then return end
  ctags_running = true
  vim.system({ 'ctags', '-R', '.' }, {}, function() ctags_running = false end)
end
vim.api.nvim_create_autocmd('QuickFixCmdPre', { pattern = 'make', callback = run_ctags })
vim.keymap.set('n', '<leader>S', run_ctags)

-- System header tags (libc, kernel, libstdc++), generated if missing, :SysTags to regenerate
local systags = vim.fn.stdpath('cache') .. '/systags'
vim.opt.tags:append(systags)
local function gen_systags()
  local cmd = {
    'ctags', '-R', '--languages=C,C++', '--kinds-C=+px', '--kinds-C++=+px',
    '--fields=+iaS', '--extras=+q',
    '-D', '__STD_TYPE=typedef',
    '-I', '__THROW,__wur,__nonnull+,__attribute__+',
    '-f', systags,
  }
  vim.list_extend(cmd, vim.fn.glob('/usr/include/*.h', false, true))
  for _, d in ipairs({ 'sys', 'bits', 'gnu', 'linux', 'asm', 'asm-generic', 'arpa', 'net', 'netinet', 'netpacket', 'c++' }) do
    table.insert(cmd, '/usr/include/' .. d)
  end
  vim.system(cmd, {}, vim.schedule_wrap(function(r)
    vim.notify(r.code == 0 and 'systags generated' or 'systags failed: ' .. r.stderr)
  end))
end
vim.api.nvim_create_user_command('SysTags', gen_systags, {})
if vim.fn.filereadable(systags) == 0 then gen_systags() end

vim.keymap.set('n', '<A-]>', '<C-]>')
vim.keymap.set('n', '<A-[>', ':pop<CR>')

vim.keymap.set('n', '<leader>g', '<C-]>')
vim.keymap.set('n', '<leader>G', ':pop<CR>')

--- Basic file explorer ---
vim.keymap.set('n', '<leader>e', ':Oil<CR>')
vim.keymap.set('n', '<leader>t', ':NvimTreeToggle<CR>')
vim.keymap.set('n', '<leader>T', ':NvimTreeFindFile<CR>')

--- Quickly go to prev/next buffer ---
vim.keymap.set('n', '<F2>', ':bprev<CR>')
vim.keymap.set('n', '<F3>', ':bnext<CR>')

--- Increment/decrement ---
vim.keymap.set({ 'n', 'x' }, '+', '<C-a>')
vim.keymap.set({ 'n', 'x' }, '-', '<C-x>')
vim.keymap.set('x', 'g+', 'g<C-a>')
vim.keymap.set('x', 'g-', 'g<C-x>')

--- Formatting (requires formatprg to be set up) ---
vim.keymap.set('v', '<leader>k', 'gq')
vim.keymap.set('n', '<leader>K', 'gggqG')

--- PLUGINS ---

local Plug = vim.fn['plug#']
vim.call('plug#begin')

Plug('nvim-treesitter/nvim-treesitter', { ['do'] = ':TSUpdate', ['branch'] = 'main' })
Plug('nvim-lua/plenary.nvim')
Plug('cocopon/iceberg.vim')
Plug('sindrets/diffview.nvim')
Plug('nvim-telescope/telescope.nvim', { ['tag'] = 'v0.2.2' })
Plug('nvim-telescope/telescope-fzf-native.nvim',
  { ['do'] = 'cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release' })

Plug('stevearc/oil.nvim')
Plug('nvim-tree/nvim-tree.lua')

vim.call('plug#end')

--- PLUGINS SETTINGS

-- Telescope
vim.keymap.set('n', '<leader>f', ':Telescope find_files<CR>')
vim.keymap.set('n', '<leader>F', ':Telescope find_files hidden=true<CR>')
vim.keymap.set('n', '<leader>s', ':Telescope tags ctags_file=tags<CR>')
vim.keymap.set('n', '<leader>b', ':Telescope buffers sort_mru=true ignore_current_buffer=true<CR>')
vim.keymap.set('n', '<leader>h', ':Telescope help_tags<CR>')
vim.keymap.set('n', '<leader>M', ':Telescope marks<CR>')
vim.keymap.set('n', '<leader>R', ':Telescope live_grep<CR>')
vim.keymap.set('n', '<leader>r', ':Telescope grep_string search=')
vim.keymap.set('v', '<leader>r', 'y:Telescope grep_string search=<C-R>"<CR>')


require('telescope').setup {
  defaults = {
    mappings = {
      i = {
        ['<C-j>'] = 'move_selection_next',
        ['<C-k>'] = 'move_selection_previous',
        ['<C-f>'] = 'results_scrolling_down',
        ['<C-b>'] = 'results_scrolling_up',
        ['<Esc>'] = 'close',
      }
    },
    layout_strategy = 'bottom_pane',
    sorting_strategy = 'ascending',
    layout_config = {
      height = 0.8,
      width = 1.0,
    },
    borderchars = {
      prompt = { "─", " ", " ", " ", "─", "─", " ", " " },
      results = { " " },
      preview = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
    }
  }
}

require('telescope').load_extension('fzf')


-- Switch between .c/.h .cpp/.hpp
vim.keymap.set('n', '<leader>;', function()
  local file = vim.fn.expand('%:p')
  local name = vim.fn.fnamemodify(file, ':r')
  local ext = vim.fn.fnamemodify(file, ':e')
  local alts = (ext == 'h' or ext == 'hpp') and {'cpp', 'c'} or {'h', 'hpp'}
  local paths = {}
  for _, alt in ipairs(alts) do
    table.insert(paths, name .. '.' .. alt)
    table.insert(paths, name:gsub('/include/', '/src/') .. '.' .. alt)
    table.insert(paths, name:gsub('/src/', '/include/') .. '.' .. alt)
  end
  for _, path in ipairs(paths) do
    if vim.fn.filereadable(path) == 1 then
      return vim.cmd.edit(path)
    end
  end
  vim.notify('Cannot switch header/source')
end)

-- Odin
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'odin',
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.makeprg = 'odin build . -debug'
    vim.opt_local.errorformat = '%f(%l:%c) %m'
  end,
})

-- C++
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'cpp' },
  callback = function()
    vim.opt_local.makeprg = './scripts/build.sh'
    vim.opt_local.formatprg = 'clang-format --assume-filename=%'
  end,
})

-- Tree-Sitter (syntax highlighting)
local parsers = { 'cpp', 'c', 'rust', 'kotlin', 'python', 'markdown', 'lua' }
require('nvim-treesitter').install(parsers)

vim.api.nvim_create_autocmd('FileType', {
  callback = function() pcall(vim.treesitter.start) end,
})

-- Oil (file explorer)
require("oil").setup({
  default_file_explorer = true,
  columns = {
    "size"
  },
  view_options = {
    show_hidden = true
  }
})

-- nvim-tree (file tree)
require('nvim-tree').setup({
  disable_netrw = false,
  hijack_netrw = false,
  git = { enable = false },
  diagnostics = { enable = false },
  modified = { enable = false },
  filesystem_watchers = { enable = true },
  renderer = { icons = { show = { git = false } } },
})

vim.cmd.colorscheme("iceberg")
