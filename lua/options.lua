local o = vim.o
local g = vim.g

-- Leader key
g.mapleader = " "
g.maplocalleader = " "

-- Indentation
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.expandtab = true
o.autoindent = true
o.smartindent = true

-- Search
o.ignorecase = true
o.smartcase = true
o.incsearch = true
o.hlsearch = true
o.grepprg = "rg --vimgrep --smart-case"

-- UI
o.termguicolors = true
o.number = true
o.signcolumn = "yes"
o.cursorline = true
o.wrap = false
o.scrolloff = 8
o.sidescrolloff = 8
o.showmode = false
o.laststatus = 3
o.switchbuf = "vsplit"
o.splitright = true
o.splitbelow = true

-- Files
o.title = true
o.confirm = true
o.swapfile = false
o.backup = false
o.undofile = true
o.undolevels = 10000
o.backspace = "indent,eol,start"

-- Editing
o.mouse = "a"
o.clipboard = "unnamedplus"
o.autocomplete = true
o.completeopt = "menu,menuone,noselect"
o.complete = ".,w,b"

