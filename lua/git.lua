local api = vim.api
local bo = vim.bo
local fn = vim.fn
local cmd = vim.cmd
local map = vim.keymap.set

local watcher

-- Helpers

local function open_git_buffer(name, lines, filetype)
    local buf = fn.bufnr(name)

    if buf == -1 then
        buf = api.nvim_create_buf(false, true)
        api.nvim_buf_set_name(buf, name)
    end

    cmd("tabnew")
    api.nvim_win_set_buf(0, buf)

    bo[buf].buftype = "nofile"
    bo[buf].bufhidden = "hide"
    bo[buf].swapfile = false
    bo[buf].filetype = filetype or "git"

    bo[buf].readonly = false
    bo[buf].modifiable = true

    api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    bo[buf].modifiable = false
    bo[buf].readonly = true

    return buf
end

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

    local function get_lines()
        local lines = {}

        for _, branch in ipairs(branches) do
            table.insert(
                lines,
                (branch == current and "* " or "  ") .. branch
            )
        end

        return lines
    end

    local buf = open_git_buffer("Git Branch", get_lines())

    local function checkout()
        local branch = api.nvim_get_current_line():sub(3)

        if branch == current then
            return
        end

        branch = branch:match("^origin/(.+)$") or branch

        vim.system({ "git", "checkout", branch }, {}, function(result)
            vim.schedule(function()
                if result.code ~= 0 then
                    vim.notify(result.stderr, vim.log.levels.ERROR)
                    return
                end

                current = fn.systemlist({
                    "git",
                    "branch",
                    "--show-current",
                })[1]

                branches = fn.systemlist({
                    "git",
                    "branch",
                    "--all",
                    "--format=%(refname:short)",
                })

                if api.nvim_buf_is_valid(buf) then
                    bo[buf].modifiable = true
                    api.nvim_buf_set_lines(buf, 0, -1, false, get_lines())
                    bo[buf].modifiable = false
                end

                watch_git_branch()
                vim.notify("Checked out to " .. branch)
            end)
        end)
    end

    map("n", "<CR>", checkout, {
        buffer = buf,
        desc = "Checkout branch",
    })

    map("n", "q", "<cmd>tabclose<cr>", {
        buffer = buf,
        desc = "Close branch list",
    })
end, {
    desc = "Show Git branches",
})

api.nvim_create_user_command("GitStatus", function()
    local function refresh()
        local status = fn.systemlist({ "git", "status" })

        if vim.v.shell_error ~= 0 then
            return vim.notify("Unable to retrieve Git status", vim.log.levels.ERROR)
        end

        local buf = fn.bufnr("Git Status")

        if buf == -1 then
            return open_git_buffer("Git Status", status)
        end

        bo[buf].readonly = false
        bo[buf].modifiable = true

        api.nvim_buf_set_lines(buf, 0, -1, false, status)

        bo[buf].modifiable = false
        bo[buf].readonly = true
    end

    refresh()

    local buf = fn.bufnr("Git Status")

    map("n", "r", refresh, {
        buffer = buf,
        desc = "Refresh Git status",
    })

    map("n", "q", "<cmd>tabclose<cr>", {
        buffer = buf,
        desc = "Close Git status",
    })
end, {
    desc = "Show Git status",
})

api.nvim_create_user_command("GitDiff", function()
    local file = fn.expand("%:p")
    local buf = api.nvim_get_current_buf()

    local root = fn.systemlist({
        "git",
        "rev-parse",
        "--show-toplevel",
    })[1]

    if vim.v.shell_error ~= 0 or not root then
        return vim.notify("Not inside a Git repository", vim.log.levels.ERROR)
    end

    local relative = vim.fs.relpath(root, file)

    local head = fn.systemlist({
        "git",
        "-C",
        root,
        "show",
        "HEAD:" .. relative,
    })

    if vim.v.shell_error ~= 0 then
        return vim.notify("File not in HEAD", vim.log.levels.ERROR)
    end

    local diff = open_git_buffer("Git Diff", head, bo[buf].filetype)

    cmd("windo diffthis")
    cmd("windo set scrollbind cursorbind")
    cmd("diffupdate")
end, {
    desc = "Compare current file with Git HEAD",
})

api.nvim_create_user_command("GitLog", function()
    local log = fn.systemlist({
        "git", "log", "--oneline", "--decorate", "--graph", "--all",
    })

    if vim.v.shell_error ~= 0 then
        return vim.notify("Unable to retrieve Git log", vim.log.levels.ERROR)
    end

    open_git_buffer("Git Log", log)
end, {
    desc = "Show Git log",
})

-- Keymaps

map("n", "<leader>gb", "<cmd>GitBranch<cr>", {
    desc = "Git branches",
})

map("n", "<leader>gs", "<cmd>GitStatus<cr>", {
    desc = "Git status",
})

map("n", "<leader>gd", "<cmd>GitDiff<cr>", {
    desc = "Git diff",
})

map("n", "<leader>gl", "<cmd>GitLog<cr>", {
    desc = "Git log",
})

