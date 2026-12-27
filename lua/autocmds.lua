vim.api.nvim_create_autocmd("FileType", {
    pattern = "netrw",
    callback = function(event)
        vim.keymap.set("n", "<C-l>", "<C-w>l", {
            buffer = event.buf,
            silent = true,
        })
    end,
})

