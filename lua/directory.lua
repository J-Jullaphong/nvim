local cmd = vim.cmd
local map = vim.keymap.set

map("n", "<C-f>", function()
    if vim.bo.filetype == "directory" then
        cmd("b#")
    else
        cmd("edit .")
    end
end, { desc = "Toggle directory browser" })

