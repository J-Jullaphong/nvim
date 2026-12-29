local map = vim.keymap.set

local opts = { noremap = true, silent = true }

-- Window navigation
map("n", "<C-h>", "<C-w>h", opts)
map("n", "<C-j>", "<C-w>j", opts)
map("n", "<C-k>", "<C-w>k", opts)
map("n", "<C-l>", "<C-w>l", opts)

-- Save and Quit
map("n", "<leader>s", "<cmd>write<CR>", opts)
map("n", "<leader>q", "<cmd>quit<CR>", opts)
map("n", "<leader>Q", "<cmd>quit!<CR>", opts)

-- Insert mode escape
map("i", "jk", "<Esc>", opts)
map("i", "kj", "<Esc>", opts)

-- Move lines
map("n", "<A-j>", "<cmd>move .+1<CR>==", opts)
map("n", "<A-k>", "<cmd>move .-2<CR>==", opts)
map("v", "<A-j>", ":move '>+1<CR>gv=gv", opts)
map("v", "<A-k>", ":move '<-2<CR>gv=gv", opts)

-- Terminal
map("n", "<leader>th", "<cmd>split | terminal<CR>", opts)
map("n", "<leader>tv", "<cmd>vsplit | terminal<CR>", opts)
map("t", "<Esc><Esc>", "<C-\\><C-n>", opts)

-- Tabs and Windows
map("n", "<Tab>", "<cmd>tabnext<CR>", opts)
map("n", "<S-Tab>", "<cmd>tabprevious<CR>", opts)
map("n", "<A-Up>", "<cmd>resize +2<CR>", opts)
map("n", "<A-Down>", "<cmd>resize -2<CR>", opts)
map("n", "<A-Left>", "<cmd>vertical resize -2<CR>", opts)
map("n", "<A-Right>", "<cmd>vertical resize +2<CR>", opts)

-- Search
map("n", "<leader>fg", "<cmd>Search<CR>", opts)
map("n", "<leader>ff", "<cmd>Find<CR>", opts)
map("n", "<Esc>", "<cmd>nohlsearch<CR>", opts)

-- Editing
map("i", "(", "()<Left>", opts)
map("i", "[", "[]<Left>", opts)
map("i", "{", "{}<Left>", opts)
map("i", "'", "''<Left>", opts)
map("i", '"', '""<Left>', opts)
map("n", "<C-_>", "gcc", { remap = true, silent = true })
map("x", "<C-_>", "gc", { remap = true, silent = true })
map("i", "<Tab>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-n>"
    end

    return "<Tab>"
end, { expr = true, silent = true })

map("i", "<S-Tab>", function()
   if vim.fn.pumvisible() == 1 then
        return "<C-p>"
    end

    return "<S-Tab>"
end, { expr = true, silent = true })

map("n", "[d", vim.diagnostic.goto_prev, opts)
map("n", "]d", vim.diagnostic.goto_next, opts)
map("n", "<leader>d", vim.diagnostic.open_float, opts)

