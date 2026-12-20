-- File handling shared by the development scripts. Paths are absolute.
local M = {}

function M.read(path)
    local file, err = io.open(path, "rb")
    if not file then
        return nil, err
    end
    local content, read_err = file:read("*a")
    file:close()
    return content, read_err
end

-- Finish the write beside the destination before replacing a tracked file.
function M.write(path, content)
    if M.read(path) == content then
        return
    end
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    local tmp = path .. "." .. vim.fn.getpid() .. ".tmp"
    local fd = assert(vim.uv.fs_open(tmp, "wx", 420)) -- 0644 before umask
    local size, err = vim.uv.fs_write(fd, content, 0)
    local closed, close_err = vim.uv.fs_close(fd)
    if size ~= #content or not closed then
        vim.uv.fs_unlink(tmp)
        error(err or close_err or "incomplete write to " .. tmp)
    end
    local ok, rename_err = vim.uv.fs_rename(tmp, path)
    if not ok then
        vim.uv.fs_unlink(tmp)
        error(rename_err)
    end
end

-- Build both variants before touching either one. Checks never write.
function M.generate(target, outputs)
    assert(#arg == 0 or (#arg == 1 and arg[1] == "--write"), "expected no arguments or --write")
    for name, content in vim.spairs(outputs) do
        local path = vim.fs.joinpath(vim.env.ELEGY_ROOT, target, name)
        if arg[1] == "--write" then
            M.write(path, content)
        else
            assert(M.read(path) == content, ("%s/%s is missing or stale. Run make %s"):format(target, name, target))
        end
    end
end

return M
