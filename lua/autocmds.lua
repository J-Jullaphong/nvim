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

