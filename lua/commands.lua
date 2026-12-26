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

