vim.api.nvim_create_autocmd("BufEnter", {
    callback = function()
        local branch = vim.fn.system("git branch --show-current 2>/dev/null")
        vim.b.git_branch = vim.v.shell_error == 0 and vim.trim(branch) or nil
    end,
})

