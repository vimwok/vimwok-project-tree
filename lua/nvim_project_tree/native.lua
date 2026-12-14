local M = {}
local core = require("nvim_editor_core")
local actions = require("nvim_project_tree.file_actions")
local ui, project = {}, {}

function M.setup(opts)
    opts = opts or {}
    ui = opts.ui or require("nvim_picker.native")
    project = opts.project or {}
end

local function change(path)
    if project.change then return project.change(path) end
    local ok, err = pcall(vim.cmd.cd, vim.fn.fnameescape(path))
    if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
    return ok
end

function M.preview(entry)
    if not entry or entry.directory then return end
    local stat = vim.uv.fs_stat(entry.path)
    -- Opening a named pipe for reading would block the editor.
    if not stat or stat.type ~= "file" or stat.size > 1024 * 1024 then
        vim.notify("Preview limited to regular files up to 1 MiB")
        return
    end
    local buf = vim.fn.bufnr(entry.path)
    local ok, lines = pcall(function()
        if buf >= 0 and vim.api.nvim_buf_is_loaded(buf) then return vim.api.nvim_buf_get_lines(buf, 0, 500, false) end
        return vim.fn.readfile(entry.path, "", 500)
    end)
    if not ok then vim.notify(tostring(lines), vim.log.levels.ERROR); return end
    for _, line in ipairs(lines) do
        if line:find("\n", 1, true) or line:find("\0", 1, true) then
            vim.notify("Binary file preview is unavailable")
            return
        end
    end
    ui.text("Preview: " .. entry.name, lines)
end
function M.browser(dir, hidden)
    if not dir and project.remember then project.remember(vim.fn.getcwd()) end
    dir = vim.fs.normalize(dir or vim.fn.getcwd())
    local items, scan = {}, vim.uv.fs_scandir(dir)
    if not scan then vim.notify("Cannot read directory: " .. dir, vim.log.levels.ERROR); return end
    while true do
        local name, kind = vim.uv.fs_scandir_next(scan)
        if not name then break end
        if hidden or name:sub(1, 1) ~= "." then
            items[#items + 1] = { name = name, path = dir .. "/" .. name, directory = kind == "directory" }
        end
    end
    table.sort(items, function(a, b)
        if a.directory ~= b.directory then return a.directory end
        return a.name < b.name
    end)
    local function refresh() M.browser(dir, hidden) end
    local function root(path)
        if change(path) then M.browser(path, hidden) else refresh() end
    end
    local function choose(entry) root(entry and (entry.directory and entry.path or vim.fs.dirname(entry.path)) or dir) end
    local function create()
        vim.ui.input({ prompt = "New file/directory (end with /): ", completion = "file", default = dir .. "/" }, function(path)
            if path and path ~= "" then
                if path:sub(1, 1) ~= "/" and path:sub(1, 1) ~= "~" then path = dir .. "/" .. path end
                if path:sub(-1) == "/" then
                    local ok, err = pcall(vim.fn.mkdir, path, "p")
                    if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
                    refresh()
                else core.open_file(path) end
            else refresh() end
        end)
    end
    local function remove(entry)
        if entry and vim.fn.confirm("Delete " .. entry.name .. "?", "&Delete\n&Cancel", 2) == 1 then
            local ok = vim.fn.delete(entry.path, entry.directory and "d" or "")
            if ok ~= 0 then vim.notify("Cannot delete (directories must be empty)", vim.log.levels.ERROR) end
        end
        refresh()
    end
    ui.pick(items, { prompt = vim.fn.fnamemodify(dir, ":~"), initial_mode = "normal",
        footer = "[ Enter open | C root | P up | F filter | n new | d delete | r rename | q close ]",
        footer_compact = "[ C root | P up | F filter | q close ]",
        filter_keys = { "/", "i", "F", "f" }, clear_keys = { "X" },
        format_item = function(entry) return (entry.directory and "+ " or "  ") .. vim.fn.strtrans(entry.name) end,
        actions = {
            P = function() root(vim.fs.dirname(dir)) end,
            ["-"] = function() root(vim.fs.dirname(dir)) end,
            B = function() M.browser(vim.fn.getcwd(), hidden) end,
            H = function() M.browser(dir, not hidden) end,
            R = refresh,
            C = choose, ["<C-]>"] = choose,
            gR = function() vim.ui.input({ prompt = "New root: ", completion = "dir", default = dir }, function(path)
                if path and path ~= "" then root(path) else refresh() end
            end) end,
            n = create, a = create,
            c = function(entry) actions.mark(entry, false); refresh() end,
            x = function(entry) actions.mark(entry, true); refresh() end,
            p = function() actions.paste(dir); refresh() end,
            y = function(entry) actions.yank(entry, "name"); refresh() end,
            Y = function(entry) actions.yank(entry, "relative"); refresh() end,
            gy = function(entry) actions.yank(entry, "absolute"); refresh() end,
            ge = function(entry) actions.yank(entry, "base"); refresh() end,
            ["<C-v>"] = function(entry)
                if entry and not entry.directory then core.open_file(entry.path, { mode = "vsplit" }) else refresh() end
            end,
            ["<C-x>"] = function(entry)
                if entry and not entry.directory then core.open_file(entry.path, { mode = "split" }) else refresh() end
            end,
            ["<C-t>"] = function(entry)
                if entry and not entry.directory then core.open_file(entry.path) else refresh() end
            end,
            ["<Tab>"] = M.preview,
            ["<BS>"] = function() root(vim.fs.dirname(dir)) end,
            t = function(entry) if entry and entry.directory then M.browser(entry.path, hidden) else refresh() end end,
            T = function() M.browser(vim.fn.getcwd(), hidden) end,
            ["<Del>"] = remove, d = remove,
            r = function(entry)
                if not entry then refresh(); return end
                vim.ui.input({ prompt = "Rename to: ", default = entry.path, completion = "file" }, function(path)
                    if path and path ~= "" and path ~= entry.path then
                        actions.move(entry, path)
                    end
                    refresh()
                end)
            end,
        } }, function(entry)
            if not entry then return end
            if entry.directory then M.browser(entry.path, hidden) else core.open_file(entry.path) end
        end)
end
return M
