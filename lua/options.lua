local opt = vim.opt
local g = vim.g
local cmd = vim.cmd

-- Leader key
g.mapleader = " "
g.maplocalleader = " "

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
opt.grepprg = "rg --vimgrep --smart-case"

-- UI
opt.termguicolors = true
opt.number = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.showmode = false
opt.laststatus = 3
opt.switchbuf = "vsplit"
opt.splitright = true
opt.splitbelow = true

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true
opt.undolevels = 10000
opt.backspace = "indent,eol,start"

-- Editing
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.autocomplete = true
opt.completeopt = { "menu", "menuone", "noselect" }
opt.complete = ".,w,b"

-- Syntax and filetypes
cmd("syntax enable")
cmd("filetype plugin indent on")

-- Diff
opt.diffopt:append("filler")
opt.diffopt:append("linematch:60")

