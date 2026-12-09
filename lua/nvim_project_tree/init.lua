local M = {}
local settings = {}
local native

function M.setup(opts)
    settings = opts or {}
    assert(settings.backend == nil or settings.backend == "native" or settings.backend == "nvim-tree",
        "Unknown project tree backend")
    native = nil
    if settings.commands ~= false then
        vim.api.nvim_create_user_command("ProjectTree", function() M.open() end, { desc = "Open project tree" })
    end
end

local function native_tree()
    if not native then
        native = require("nvim_project_tree.native")
        native.setup(settings)
    end
    return native
end

function M.prepare()
    local adapter = require("nvim_project_tree.nvim_tree")
    adapter.setup()
    return adapter
end

function M.open(dir)
    if settings.backend == "nvim-tree" then
        if settings.load then settings.load() end
        local backend = M.prepare()
        if dir then return require("nvim-tree.api").tree.open({ path = dir }) end
        return backend.open()
    end
    return native_tree().browser(dir)
end

function M.history()
    if settings.backend == "nvim-tree" then
        if settings.load then settings.load() end
        return M.prepare().history()
    end
    if settings.project and settings.project.history then return settings.project.history() end
end

function M.preview(entry)
    return native_tree().preview(entry)
end

return M
