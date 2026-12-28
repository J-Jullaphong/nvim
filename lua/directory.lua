local bo = vim.bo
local fn = vim.fn
local cmd = vim.cmd
local map = vim.keymap.set

local clipboard = {}
local clipboard_action = nil

map("n", "<C-f>", function()
    if bo.filetype == "directory" then
        cmd("b#")
    else
        cmd("edit .")
    end
end, { desc = "Toggle directory browser" })

map("n", "<leader>t", function()
    if bo.filetype ~= "directory" then
        return
    end

    local file = fn.expand("<cfile>")
    if file ~= "" then
        cmd("tabedit " .. fn.fnameescape(file))
    end
end, { desc = "Open directory entry in new tab" })

map("n", "<leader>A", function()
    if bo.filetype ~= "directory" then
        return
    end

    local current_dir = fn.expand("%:p")
    local entry = fn.expand("<cfile>")
    local parent_dir = current_dir

    if entry ~= "" then
        local target = fn.fnamemodify(current_dir .. "/" .. entry, ":p")

        if fn.isdirectory(target) == 1 then
            parent_dir = target
        end
    end

    local name = fn.input("Create file/directory: ")
    if name == "" then
        return
    end

    local path = parent_dir .. "/" .. name

    if name:sub(-1) == "/" then
        fn.mkdir(path, "p")
    else
        fn.mkdir(fn.fnamemodify(path, ":h"), "p")
        fn.writefile({}, path)
    end

    cmd("edit " .. fn.fnameescape(current_dir))
end, { desc = "Create file or directory" })

map("n", "<leader>R", function()
    if bo.filetype ~= "directory" then
        return
    end

    local current_dir = fn.expand("%:p")
    local entry = fn.expand("<cfile>")

    if entry == "" or entry == "." or entry == ".." then
        return
    end

    local old_path = current_dir .. "/" .. entry
    local new_name = fn.input("Rename to: ", entry)

    if new_name == "" or new_name == entry then
        return
    end

    local new_path = current_dir .. "/" .. new_name

    if fn.filereadable(new_path) == 1
        or fn.isdirectory(new_path) == 1 then
        vim.notify("Destination already exists", vim.log.levels.ERROR)
        return
    end

    local ok, err = vim.uv.fs_rename(old_path, new_path)

    if not ok then
        vim.notify("Rename failed: " .. err, vim.log.levels.ERROR)
        return
    end

    cmd("edit " .. fn.fnameescape(current_dir))
end, { desc = "Rename file or directory" })

map("n", "<leader>D", function()
    if bo.filetype ~= "directory" then
        return
    end

    local current_dir = fn.expand("%:p")
    local entry = fn.expand("<cfile>")

    if entry == "" or entry == "." or entry == ".." then
        return
    end

    local path = current_dir .. "/" .. entry

    if fn.filereadable(path) ~= 1 and fn.isdirectory(path) ~= 1 then
        return
    end

    local is_dir = fn.isdirectory(path) == 1
    local message = is_dir
        and "Recursively delete '" .. entry .. "' and all its contents?"
        or "Delete '" .. entry .. "'?"

    local confirm = fn.confirm(message, "&Yes\n&No", 2)

    if confirm ~= 1 then
        return
    end

    local result = fn.delete(path, "rf")

    if result ~= 0 then
        vim.notify("Delete failed: " .. path, vim.log.levels.ERROR)
        return
    end

    cmd("edit " .. fn.fnameescape(current_dir))
end, { desc = "Delete file or directory recursively" })

map("n", "<leader>X", function()
    if bo.filetype ~= "directory" then
        return
    end

    local entry = fn.expand("<cfile>")
    if entry == "" or entry == "." or entry == ".." then
        return
    end

    clipboard = { fn.expand("%:p") .. "/" .. entry }
    clipboard_action = "cut"

    vim.notify("Cut: " .. entry)
end, { desc = "Cut file or directory" })

map("n", "<leader>C", function()
    if bo.filetype ~= "directory" then
        return
    end

    local entry = fn.expand("<cfile>")
    if entry == "" or entry == "." or entry == ".." then
        return
    end

    clipboard = { fn.expand("%:p") .. "/" .. entry }
    clipboard_action = "copy"

    vim.notify("Copied: " .. entry)
end, { desc = "Copy file or directory" })

map("n", "<leader>V", function()
    if bo.filetype ~= "directory" then
        return
    end

    if #clipboard == 0 then
        vim.notify("Clipboard is empty", vim.log.levels.WARN)
        return
    end

    local destination = fn.expand("%:p")

    for _, source in ipairs(clipboard) do
        source = vim.fs.normalize(source)

        local name = fn.fnamemodify(source, ":t")
        local target = vim.fs.joinpath(destination, name)

        if fn.filereadable(target) == 1
            or fn.isdirectory(target) == 1 then
            vim.notify("Already exists: " .. name, vim.log.levels.ERROR)
            return
        end

        local ok, err

        if clipboard_action == "cut" then
            ok, err = vim.uv.fs_rename(source, target)
        else
            local function copy_recursive(src, dst)
                local stat = vim.uv.fs_stat(src)
                if not stat then
                    return false, "Source does not exist"
                end

                if stat.type == "directory" then
                    fn.mkdir(dst, "p")

                    for _, item in ipairs(fn.readdir(src)) do
                        local success, message = copy_recursive(
                            src .. "/" .. item,
                            dst .. "/" .. item
                        )
                        if not success then
                            return false, message
                        end
                    end
                else
                    local success, message = vim.uv.fs_copyfile(src, dst)
                    if not success then
                        return false, message
                    end
                end

                return true
            end

            ok, err = copy_recursive(source, target)
        end

        if not ok then
            vim.notify("Paste failed: " .. tostring(err), vim.log.levels.ERROR)
            return
        end
    end

    if clipboard_action == "cut" then
        clipboard = {}
        clipboard_action = nil
    end

    vim.notify("Paste completed")
    cmd("edit " .. fn.fnameescape(destination))
end, { desc = "Paste file or directory" })

