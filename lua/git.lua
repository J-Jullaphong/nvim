local api = vim.api
local bo = vim.bo
local fn = vim.fn
local cmd = vim.cmd
local map = vim.keymap.set

local watcher

-- Helpers

local function open_git_buffer(name, lines, filetype)
    local buf = fn.bufnr(name)

    if buf == -1 or not api.nvim_buf_is_valid(buf) then
        buf = api.nvim_create_buf(false, true)
        api.nvim_buf_set_name(buf, name)
    end

    cmd("tab sbuffer " .. buf)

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
    local root = fn.systemlist({
        "git", "rev-parse", "--show-toplevel",
    })[1]

    if vim.v.shell_error ~= 0 or not root then
        return vim.notify(
            "Not inside a Git repository",
            vim.log.levels.ERROR
        )
    end

    local buf = fn.bufnr("Git Status")
    local buffer_ns = api.nvim_create_namespace("git_status")
    local file_rows = {}

    local function git(args, callback)
        local command = { "git", "-C", root }
        vim.list_extend(command, args)

        vim.system(command, {}, function(result)
            vim.schedule(function()
                if result.code ~= 0 then
                    vim.notify(
                        result.stderr ~= "" and result.stderr
                            or "Git command failed",
                        vim.log.levels.ERROR
                    )
                    return
                end

                if callback then
                    callback()
                end
            end)
        end)
    end

    local function refresh()
        local result = fn.systemlist({
            "git", "-C", root,
            "status", "--porcelain=v1",
            "--untracked-files=all",
        })

        if vim.v.shell_error ~= 0 then
            return vim.notify(
                "Unable to retrieve Git status",
                vim.log.levels.ERROR
            )
        end

        local staged = {}
        local unstaged = {}

        file_rows = {}

        for _, entry in ipairs(result) do
            local index = entry:sub(1, 1)
            local working = entry:sub(2, 2)
            local file = entry:sub(4)

            if index ~= " " and index ~= "?" then
                table.insert(staged, {
                    path = file,
                    status = index,
                })
            end

            if working ~= " " or index == "?" then
                table.insert(unstaged, {
                    path = file,
                    status = working == "?" and "?" or working,
                })
            end
        end

        local branch = fn.systemlist({
            "git", "-C", root,
            "branch", "--show-current",
        })[1]

        local upstream = fn.systemlist({
            "git", "-C", root,
            "rev-parse", "--abbrev-ref", "@{upstream}",
        })[1]

        local ahead, behind = 0, 0

        if vim.v.shell_error == 0 and upstream then
            local counts = fn.systemlist({
                "git", "-C", root,
                "rev-list", "--left-right", "--count",
                "HEAD...@{upstream}",
            })[1]

            if counts then
                ahead, behind = counts:match("(%d+)%s+(%d+)")
                ahead = tonumber(ahead) or 0
                behind = tonumber(behind) or 0
            end
        end

        local lines = {
            "Branch: " .. (branch ~= "" and branch or "(detached)"),
            "Remote: " .. (upstream or "(no upstream)"),
            "Ahead:  " .. ahead,
            "Behind: " .. behind,
            "",
        }

        local function add_section(title, files, is_staged)
            local title_row = #lines

            table.insert(lines, title)
            table.insert(lines, ("-"):rep(fn.strdisplaywidth(title)))
            table.insert(lines, "")

            for _, item in ipairs(files) do
                table.insert(
                    lines,
                    string.format("  [%s] %s", item.status, item.path)
                )

                file_rows[#lines] = {
                    path = item.path,
                    staged = is_staged,
                }
            end

            if #files == 0 then
                table.insert(lines, "  (none)")
            end

            table.insert(lines, "")

            return {
                title_row = title_row,
                title = title,
            }
        end

        local sections = {
            add_section("Changes to be committed:", staged, true),
            add_section("Changes not staged for commit:", unstaged, false),
        }

        if buf == -1 or not api.nvim_buf_is_valid(buf) then
            buf = open_git_buffer("Git Status", lines)
        else
            bo[buf].readonly = false
            bo[buf].modifiable = true

            api.nvim_buf_set_lines(buf, 0, -1, false, lines)

            bo[buf].modifiable = false
            bo[buf].readonly = true
        end

        api.nvim_buf_clear_namespace(buf, buffer_ns, 0, -1)

        for _, section in ipairs(sections) do
            api.nvim_buf_set_extmark(
                buf,
                buffer_ns,
                section.title_row,
                0,
                {
                    end_col = #section.title,
                    hl_group = "Directory",
                }
            )

            api.nvim_buf_set_extmark(
                buf,
                buffer_ns,
                section.title_row + 1,
                0,
                {
                    end_col = fn.strdisplaywidth(section.title),
                    hl_group = "NonText",
                }
            )
        end
    end

    local function get_current_file()
        local row = api.nvim_win_get_cursor(0)[1]
        return file_rows[row]
    end

    local function stage()
        local item = get_current_file()

        if not item then
            return
        end

        if item.staged then
            return vim.notify("File is already staged")
        end

        git({ "add", "--", item.path }, function()
            refresh()
            vim.notify("Staged: " .. item.path)
        end)
    end

    local function unstage()
        local item = get_current_file()

        if not item then
            return
        end

        if not item.staged then
            return vim.notify("File is not staged")
        end

        git({
            "restore", "--staged", "--", item.path,
        }, function()
            refresh()
            vim.notify("Unstaged: " .. item.path)
        end)
    end

    local function stage_all()
        git({ "add", "." }, function()
            refresh()
            vim.notify("All changes staged")
        end)
    end

    local function commit()
        vim.ui.input({
            prompt = "Commit message: ",
        }, function(message)
            if not message or message == "" then
                return
            end

            git({ "commit", "-m", message }, function()
                refresh()

                if watch_git_branch then
                    watch_git_branch()
                end

                vim.notify("Commit successful")
            end)
        end)
    end

    local function pull()
        git({ "pull", "--ff-only" }, function()
            refresh()
            watch_git_branch()
            vim.notify("Git pull successful")
        end)
    end

    local function push()
        git({ "push" }, function()
            refresh()
            vim.notify("Git push successful")
        end)
    end

    refresh()

    if fn.bufwinnr(buf) == -1 then
        cmd("tab sbuffer " .. buf)
    end

    map("n", "a", stage, {
        buffer = buf,
        desc = "Stage file",
    })

    map("n", "u", unstage, {
        buffer = buf,
        desc = "Unstage file",
    })

    map("n", "<leader>a", stage_all, {
        buffer = buf,
        desc = "Stage all changes",
    })

    map("n", "<leader>gc", commit, {
        buffer = buf,
        desc = "Git commit",
    })

    map("n", "<leader>gp", pull, {
        buffer = buf,
        desc = "Git pull",
    })

    map("n", "<leader>gP", push, {
        buffer = buf,
        desc = "Git push",
    })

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

    open_git_buffer("Git Diff", head, bo[buf].filetype)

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

