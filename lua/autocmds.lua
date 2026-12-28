vim.api.nvim_create_autocmd("User", {
  pattern = "DirReadPost",
  callback = function()
    local path = vim.fn.expand("%:p")

    vim.api.nvim_buf_set_lines(0, 0, 0, false, {
      path,
      string.rep("-", #path),
      "",
    })
  end,
})

local function update_git_branch()
    local branch = vim.fn.systemlist("git branch --show-current 2>/dev/null")
    vim.g.git_branch = vim.v.shell_error == 0 and branch[1] or nil
end

vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged", "FocusGained" }, {
    callback = update_git_branch,
})

