local modes = {
    n = "NORMAL",
    i = "INSERT",
    v = "VISUAL",
    V = "V-LINE",
    ["\22"] = "V-BLOCK",
    R = "REPLACE",
    c = "COMMAND",
    t = "TERMINAL",
}

_G.statusline_mode = function()
    local mode = vim.fn.mode()
    local colors = {
        n = "StlNormal",
        i = "StlInsert",
        v = "StlVisual",
        V = "StlVisual",
        ["\22"] = "StlVisual",
        R = "StlReplace",
        c = "StlCommand",
        t = "StlTerminal",
    }

    return "%#" .. (colors[mode] or "StlNormal") .. "# "
        .. (modes[mode] or mode:upper()) .. " %*"
end

_G.statusline_git = function()
    local branch = vim.b.git_branch
    return branch and ("%#StlGit# " .. branch .. " %*") or ""
end

vim.opt.statusline = "%{%v:lua.statusline_mode()%}%{%v:lua.statusline_git()%} %{expand('%:.')} %m%=%l:%c"

