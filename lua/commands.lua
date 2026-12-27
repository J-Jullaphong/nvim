vim.api.nvim_create_user_command("Search", function()
    vim.ui.input({ prompt = "Search: " }, function(query)
        if not query or query == "" then
            return
        end

        for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)

            if vim.bo[buf].filetype == "netrw" then
                vim.api.nvim_win_close(win, true)
            end
        end

        vim.cmd("silent grep! " .. vim.fn.shellescape(query))
        vim.cmd("topleft vertical copen")
        vim.cmd("vertical resize " .. math.floor(vim.o.columns / 2))
    end)
end, {
    desc = "Search inside files using grep",
})

vim.api.nvim_create_user_command("GitDiff", function()
  local file = vim.fn.expand("%:p")
  local buf = vim.api.nvim_get_current_buf()
  local root = vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]
  local relative = vim.fs.relpath(root, file)
  local head = vim.fn.systemlist({ "git", "-C", root, "show", "HEAD:" .. relative })

  if vim.v.shell_error ~= 0 then
    return vim.notify("File not in HEAD", vim.log.levels.ERROR)
  end

  vim.cmd("tab split | rightbelow vsplit")

  local diff = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(diff, 0, -1, false, head)

  vim.bo[diff].buftype = "nofile"
  vim.bo[diff].bufhidden = "wipe"
  vim.bo[diff].modifiable = false
  vim.bo[diff].readonly = true
  vim.bo[diff].filetype = vim.bo[buf].filetype

  vim.api.nvim_win_set_buf(0, buf)

  vim.cmd("wincmd l")
  vim.api.nvim_win_set_buf(0, diff)

  vim.cmd("windo diffthis")
  vim.cmd("windo set scrollbind cursorbind")
  vim.cmd("diffupdate")
end, { desc = "Compare current file with Git HEAD" })

