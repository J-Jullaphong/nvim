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

vim.api.nvim_create_user_command("Find", function()
    vim.ui.input({ prompt = "Find: " }, function(query)
        if not query or query == "" then
            return
        end

        local files = vim.fn.systemlist({
            "rg",
            "--files",
            "--color",
            "never",
            "--glob", "*" .. query .. "*",
        })

        if vim.v.shell_error ~= 0 then
            vim.notify("File search failed", vim.log.levels.ERROR)
            return
        end

        local items = {}

        for _, file in ipairs(files) do
            table.insert(items, {
                filename = file,
                lnum = 1,
                text = file,
            })
        end

        vim.fn.setqflist({}, "r", {
            title = "Find: " .. query,
            items = items,
        })

        vim.cmd("topleft vertical copen")
        vim.cmd("vertical resize " .. math.floor(vim.o.columns / 2))
    end)
end, {
    desc = "Find files by name",
})

