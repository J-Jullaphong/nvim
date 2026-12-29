local api = vim.api
local bo = vim.bo
local fn = vim.fn
local cmd = vim.cmd
local map = vim.keymap.set

local watcher

-- Helpers

local function update_git_branch()
    vim.g.git_branch = nil

    local head = vim.trim(fn.system({
        "git", "-C", fn.getcwd(),
        "rev-parse", "--path-format=absolute", "--git-path", "HEAD",
    }))

    if vim.v.shell_error == 0 and head ~= "" then
        local file = io.open(head, "r")

        if file then
            local content = file:read("*l")
            file:close()

            vim.g.git_branch = content and (
                content:match("ref: refs/heads/(.+)")
                or content:sub(1, 7)
            ) or nil
        end
    end

    cmd("redrawstatus")
end

local function watch_git_branch()
    if watcher then
        watcher:stop()
        watcher:close()
        watcher = nil
    end

    update_git_branch()

    local head = vim.trim(fn.system({
        "git", "-C", fn.getcwd(),
        "rev-parse", "--path-format=absolute", "--git-path", "HEAD",
    }))

    if vim.v.shell_error ~= 0 or head == "" then
        return
    end

    watcher = vim.uv.new_fs_event()
    watcher:start(
        vim.fs.dirname(head),
        {},
        vim.schedule_wrap(update_git_branch)
    )
end

api.nvim_create_autocmd({
    "VimEnter",
    "DirChanged",
    "ShellCmdPost"
}, {
    callback = watch_git_branch,
})

api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
        if watcher then
            watcher:stop()
            watcher:close()
        end
    end,
})

api.nvim_create_user_command("GitBranch", function()
    local branches = fn.systemlist({
        "git",
        "branch",
        "--all",
        "--format=%(refname:short)",
    })

    if vim.v.shell_error ~= 0 or #branches == 0 then
        return vim.notify("No Git branches found", vim.log.levels.WARN)
    end

    local current = fn.systemlist({
        "git",
        "branch",
        "--show-current",
    })[1]

    vim.ui.select(branches, {
        prompt = "Checkout Git branch:",
        format_item = function(branch)
            return branch == current and ("* " .. branch) or ("  " .. branch)
        end,
    }, function(choice)
        if not choice or choice == current then
            return
        end

        local branch = choice:match("^origin/(.+)$") or choice

        vim.system({ "git", "checkout", branch }, {}, function(result)
            vim.schedule(function()
                if result.code ~= 0 then
                    vim.notify(result.stderr, vim.log.levels.ERROR)
                    return
                end

                watch_git_branch()
                vim.notify("Checked out to " .. choice)
            end)
        end)
    end)
end, { desc = "Checkout Git branch" })

api.nvim_create_user_command("GitDiff", function()
    local file = fn.expand("%:p")
    local buf = api.nvim_get_current_buf()
    local root = fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]

    if vim.v.shell_error ~= 0 or not root then
        return vim.notify("Not inside a Git repository", vim.log.levels.ERROR)
    end

    local relative = vim.fs.relpath(root, file)
    local head = fn.systemlist({
        "git", "-C", root, "show", "HEAD:" .. relative,
    })

    if vim.v.shell_error ~= 0 then
        return vim.notify("File not in HEAD", vim.log.levels.ERROR)
    end

    cmd("tab split | rightbelow vsplit")

    local diff = api.nvim_create_buf(false, true)
    api.nvim_buf_set_lines(diff, 0, -1, false, head)

    bo[diff].buftype = "nofile"
    bo[diff].bufhidden = "wipe"
    bo[diff].modifiable = false
    bo[diff].readonly = true
    bo[diff].filetype = bo[buf].filetype

    api.nvim_win_set_buf(0, buf)

    cmd("wincmd l")
    api.nvim_win_set_buf(0, diff)

    cmd("windo diffthis")
    cmd("windo set scrollbind cursorbind")
    cmd("diffupdate")
end, { desc = "Compare current file with Git HEAD" })

-- Keymaps

map("n", "<leader>gb", "<cmd>GitBranch<cr>", {
    desc = "Git branches",
})

map("n", "<leader>gd", "<cmd>GitDiff<cr>", {
    desc = "Git diff",
})
