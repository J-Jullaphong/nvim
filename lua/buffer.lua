local api = vim.api
local bo = vim.bo
local fn = vim.fn
local cmd = vim.cmd
local map = vim.keymap.set

local picker = nil

local buffer_ns = api.nvim_create_namespace("buffer_list")

-- Helpers

local function in_buffer_list()
    return bo.filetype == "buffer"
end

local function current_entry()
    local line = fn.getline(".")

    if line == "" then
        return nil
    end

    return tonumber(line:match("^%[(%d+)%]"))
end

local function listed_buffers()
    local buffers = {}

    for _, buf in ipairs(api.nvim_list_bufs()) do
        if api.nvim_buf_is_valid(buf)
            and vim.bo[buf].buflisted
            and buf ~= picker
        then
            table.insert(buffers, buf)
        end
    end

    table.sort(buffers)

    return buffers
end

local function buffer_name(buf)
    local name = api.nvim_buf_get_name(buf)

    if name == "" then
        return "[No Name]"
    end

    if vim.bo[buf].filetype == "directory" then
        return fn.fnamemodify(name, ":~")
    end

    return fn.fnamemodify(name, ":~:.")
end

-- Rendering

local function render()
    if not picker or not api.nvim_buf_is_valid(picker) then
        return
    end

    local lines = {}

    for _, buf in ipairs(listed_buffers()) do
        local name = buffer_name(buf)
        local modified = vim.bo[buf].modified and " [+]" or ""

        table.insert(lines, ("[%d] %s%s"):format(buf, name, modified))
    end

    if #lines == 0 then
        lines = { "No listed buffers" }
    end

    local title = "Buffers"

    table.insert(lines, 1, "")
    table.insert(lines, 1, ("-"):rep(fn.strdisplaywidth(title)))
    table.insert(lines, 1, title)

    vim.bo[picker].modifiable = true
    api.nvim_buf_set_lines(picker, 0, -1, false, lines)

    api.nvim_buf_clear_namespace(picker, buffer_ns, 0, -1)
    api.nvim_buf_set_extmark(picker, buffer_ns, 0, 0, { end_col = #title, hl_group = "Directory" })
    api.nvim_buf_set_extmark(picker, buffer_ns, 1, 0, { end_col = #title, hl_group = "NonText" })

    vim.bo[picker].modifiable = false

    for _, win in ipairs(api.nvim_list_wins()) do
        if api.nvim_win_get_buf(win) == picker then
            local row = api.nvim_win_get_cursor(win)[1]

            api.nvim_win_set_cursor(win, {
                math.max(4, math.min(row, #lines)),
                0,
            })
        end
    end
end

-- Buffer operations

local function open_entry(command)
    if not in_buffer_list() then
        return
    end

    local buf = current_entry()

    if not buf or not api.nvim_buf_is_valid(buf) then
        return
    end

    if command then
        cmd(command)
    end

    api.nvim_set_current_buf(buf)
end

local function refresh()
    if not picker or not api.nvim_buf_is_valid(picker) then
        return
    end

    local visible = false

    for _, win in ipairs(api.nvim_list_wins()) do
        if api.nvim_win_get_buf(win) == picker then
            visible = true
            break
        end
    end

    if visible then
        render()
    end
end

-- Buffer listing

local function open_list()
    if picker and api.nvim_buf_is_valid(picker) and
        not api.nvim_buf_is_loaded(picker) then
            api.nvim_buf_delete(picker, { force = true })
            picker = nil
    end

    if picker and api.nvim_buf_is_valid(picker) then
        for _, win in ipairs(api.nvim_list_wins()) do
            if api.nvim_win_get_buf(win) == picker then
                api.nvim_set_current_win(win)
                render()
                return
            end
        end

        api.nvim_set_current_buf(picker)
        render()
        return
    end

    cmd.enew()

    picker = api.nvim_get_current_buf()

    api.nvim_buf_set_name(picker, "Buffers")
    vim.bo[picker].buftype = "nofile"
    vim.bo[picker].bufhidden = "hide"
    vim.bo[picker].buflisted = false
    vim.bo[picker].swapfile = false
    vim.bo[picker].modifiable = true
    vim.bo[picker].readonly = false
    vim.bo[picker].filetype = "buffer"

    map("n", "<CR>", function()
        open_entry()
    end, {
        buffer = picker,
        desc = "Open selected buffer",
    })

    map("n", "a", function()
        open_entry("vsplit")
    end, {
        buffer = picker,
        desc = "Open selected buffer in vertical split",
    })

    map("n", "o", function()
        open_entry("split")
    end, {
        buffer = picker,
        desc = "Open selected buffer in horizontal split",
    })

    map("n", "<leader>o", function()
        if not in_buffer_list() then
            return
        end

        local buf = current_entry()

        if not buf or not api.nvim_buf_is_valid(buf) then
            return
        end

        cmd("tab split")
        api.nvim_set_current_buf(buf)
    end, {
        buffer = picker,
        desc = "Open buffer in new tab",
        nowait = true,
    })

    map("n", "R", render, {
        buffer = picker,
        desc = "Refresh buffer listing",
    })

    render()
end

-- Autocmds

local group = api.nvim_create_augroup("BufferList", {
    clear = true,
})

api.nvim_create_autocmd({
    "BufAdd",
    "BufDelete",
    "BufWipeout",
    "BufFilePost",
    "BufEnter",
}, {
    group = group,
    callback = function()
        vim.schedule(refresh)
    end,
})

api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = "modified",
    callback = function()
        vim.schedule(refresh)
    end,
})

-- Keymaps

map("n", "<leader>bl", open_list, {
    desc = "Open buffer listing",
    nowait = true,
})

