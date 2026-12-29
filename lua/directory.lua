local api = vim.api
local bo = vim.bo
local fn = vim.fn
local uv = vim.uv
local cmd = vim.cmd
local map = vim.keymap.set

local clipboard = {
    path = nil,
    action = nil,
}

-- Helpers

local function in_directory()
    return bo.filetype == "directory"
end

local function is_directory(path)
    local stat = uv.fs_lstat(path)
    return stat ~= nil and stat.type == "directory"
end

local function current_dir()
    return fn.expand("%:p")
end

local function current_entry()
    local line = fn.getline(".")

    if line == "" then
        return nil
    end

    return line:gsub("/$", "")
end

local function join(...)
    return vim.fs.joinpath(...)
end

local function exists(path)
    return uv.fs_lstat(path) ~= nil
end

local function refresh()
    local dir = current_dir()

    vim.cmd.bwipeout({ bang = true })
    vim.cmd.edit(vim.fn.fnameescape(dir))
end

local function notify(message, level)
    vim.notify(message, level or vim.log.levels.INFO)
end

local function entry_path()
    local entry = current_entry()

    if not entry then
        return nil
    end

    return join(current_dir(), entry)
end

-- Filesystem operations

local function copy_recursive(source, destination)
    local stat = uv.fs_lstat(source)

    if not stat then
        return false, "Source does not exist"
    end

    if stat.type == "link" then
        local target, err = uv.fs_readlink(source)

        if not target then
            return false, err
        end

        return uv.fs_symlink(target, destination)
    end

    if stat.type == "directory" then
        local ok, err = fn.mkdir(destination, "p")

        if ok == 0 then
            return false, err or "Could not create directory"
        end

        for _, item in ipairs(fn.readdir(source)) do
            local success, message = copy_recursive(
                join(source, item),
                join(destination, item)
            )

            if not success then
                return false, message
            end
        end
    else
        local ok, err = uv.fs_copyfile(source, destination)

        if not ok then
            return false, err
        end
    end

    return true
end

local function create_entry()
    if not in_directory() then
        return
    end

    local dir = current_dir()
    local parent = dir
    local entry = current_entry()

    if entry then
        local target = join(dir, entry)

        if is_directory(target) then
            parent = target
        end
    end

    local name = fn.input("Create file/directory: ")

    if name == "" then
        return
    end

    local path = join(parent, name)

    if name:sub(-1) == "/" then
        local ok, err = fn.mkdir(path, "p")

        if ok == 0 then
            notify("Create failed: " .. tostring(err), vim.log.levels.ERROR)
            return
        end
    else
        local ok, err = fn.mkdir(fn.fnamemodify(path, ":h"), "p")

        if ok == 0 then
            notify("Create failed: " .. tostring(err), vim.log.levels.ERROR)
            return
        end

        ok, err = fn.writefile({}, path)

        if ok ~= 0 then
            notify("Create failed: " .. tostring(err), vim.log.levels.ERROR)
            return
        end
    end

    refresh()
end

local function rename_entry()
    if not in_directory() then
        return
    end

    local source = entry_path()

    if not source then
        return
    end

    local entry = current_entry()
    local name = fn.input("Rename to: ", entry)

    if name == "" or name == entry then
        return
    end

    local destination = join(current_dir(), name)

    if exists(destination) then
        notify("Destination already exists", vim.log.levels.ERROR)
        return
    end

    local ok, err = uv.fs_rename(source, destination)

    if not ok then
        notify("Rename failed: " .. tostring(err), vim.log.levels.ERROR)
        return
    end

    refresh()
end

local function delete_entry()
    if not in_directory() then
        return
    end

    local path = entry_path()

    if not path or not exists(path) then
        return
    end

    local entry = current_entry()
    local is_dir = is_directory(path)

    local message = is_dir
        and ("Recursively delete '%s' and all its contents?"):format(entry)
        or ("Delete '%s'?"):format(entry)

    if fn.confirm(message, "&Yes\n&No", 2) ~= 1 then
        return
    end

    local result = fn.delete(path, "rf")

    if result ~= 0 then
        notify("Delete failed: " .. path, vim.log.levels.ERROR)
        return
    end

    refresh()
end

local function set_clipboard(action)
    if not in_directory() then
        return
    end

    local path = entry_path()

    if not path then
        return
    end

    clipboard.path = path
    clipboard.action = action

    notify(("%s: %s"):format(action == "cut" and "Cut" or "Copied", current_entry()))
end

local function unique_destination(destination, name)
    local path = join(destination, name)

    if not exists(path) then
        return path
    end

    local base, extension = name:match("^(.*)(%.[^.]*)$")

    if not base or base == "" then
        base = name
        extension = ""
    end

    local index = 1

    repeat
        local new_name = ("%s (%d)%s"):format(base, index, extension)
        path = join(destination, new_name)
        index = index + 1
    until not exists(path)

    return path
end

local function paste_entry()
    if not in_directory() then
        return
    end

    local source = clipboard.path

    if not source then
        notify("Clipboard is empty", vim.log.levels.WARN)
        return
    end

    source = vim.fs.normalize(source)

    if not exists(source) then
        notify("Clipboard source no longer exists", vim.log.levels.ERROR)
        return
    end

    local destination = current_dir()
    local name = fn.fnamemodify(source, ":t")
    local target = unique_destination(destination, name)

    if is_directory(source) then
        local source_real = uv.fs_realpath(source)
        local destination_real = uv.fs_realpath(destination)

        if source_real and destination_real then
            local relative = vim.fs.relpath(source_real, destination_real)

            if relative == "." or (
                relative
                and (relative == ".." or relative:sub(1, 3) == "../")
            ) then
                notify("Cannot paste a directory into itself", vim.log.levels.ERROR)
                return
            end
        end
    end

    local ok, err

    if clipboard.action == "cut" then
        ok, err = uv.fs_rename(source, target)
    else
        ok, err = copy_recursive(source, target)
    end

    if not ok then
        notify("Paste failed: " .. tostring(err), vim.log.levels.ERROR)
        return
    end

    if clipboard.action == "cut" then
        clipboard.path = nil
        clipboard.action = nil
    end

    notify("Paste completed")
    refresh()
end

-- Autocmds
api.nvim_create_autocmd("User", {
  pattern = "DirReadPost",
  callback = function()
    local path = fn.fnamemodify(fn.expand("%:p"), ":~")

    api.nvim_buf_set_lines(0, 0, 0, false, {
      path,
      string.rep("-", #path),
      "",
    })

    api.nvim_buf_add_highlight(0, -1, "Comment", 0, 0, -1)
    api.nvim_buf_add_highlight(0, -1, "NonText", 1, 0, -1)
  end,
})

-- Keymaps

map("n", "<leader>e", function()
    cmd(in_directory() and "b#" or "edit .")
end, {
    desc = "Toggle directory browser",
    nowait = true
})

map("n", "<leader>o", function()
    if not in_directory() then
        return
    end

    local path = entry_path()

    if path then
        cmd("tabedit " .. fn.fnameescape(path))
    end
end, {
    desc = "Open directory entry in new tab",
    nowait = true
})

map("n", "<leader>A", create_entry, {
    desc = "Create file or directory",
})

map("n", "<leader>R", rename_entry, {
    desc = "Rename file or directory",
})

map("n", "<leader>D", delete_entry, {
    desc = "Delete file or directory recursively",
})

map("n", "<leader>X", function()
    set_clipboard("cut")
end, { desc = "Cut file or directory" })

map("n", "<leader>C", function()
    set_clipboard("copy")
end, { desc = "Copy file or directory" })

map("n", "<leader>V", paste_entry, {
    desc = "Paste file or directory",
})

