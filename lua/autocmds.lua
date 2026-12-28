local function update_git_branch()
    local branch = vim.fn.systemlist("git branch --show-current 2>/dev/null")
    vim.g.git_branch = vim.v.shell_error == 0 and branch[1] or nil
end

vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged", "FocusGained" }, {
    callback = update_git_branch,
})

