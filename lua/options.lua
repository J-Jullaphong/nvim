local opt = vim.opt
local g = vim.g
local cmd = vim.cmd

-- Leader key
g.mapleader = " "
g.maplocalleader = " "

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true

-- UI
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.showmode = false
opt.laststatus = 3
opt.splitright = true
opt.splitbelow = true
opt.statusline = [[ %{%get({'n':'NORMAL','i':'INSERT','v':'VISUAL','V':'V-LINE',"\<C-v>":'V-BLOCK','R':'REPLACE','c':'COMMAND','t':'TERMINAL'},mode(),mode())%} | %f %m%=%l:%c ]]

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true
opt.undolevels = 10000
opt.backspace = "indent,eol,start"

-- Editing
opt.mouse = "a"
opt.clipboard = "unnamedplus"

-- Netrw
g.netrw_liststyle = 3

-- Syntax and filetypes
cmd("syntax enable")
cmd("filetype plugin indent on")

