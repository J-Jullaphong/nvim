vim.api.nvim_create_user_command("Search", function()
    vim.ui.input({ prompt = "Search: " }, function(query)
        if not query or query == "" then
            return
        end

        vim.cmd("silent grep! " .. vim.fn.shellescape(query))
        vim.cmd("topleft vertical copen")
        vim.cmd("vertical resize " .. math.floor(vim.o.columns / 2))
    end)
end, {
    desc = "Search inside files using grep",
})

