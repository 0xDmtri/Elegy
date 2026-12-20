-- A small msgpack-rpc client: starts a Neovim with --embed and talks to it
-- over its stdin and stdout. Unlike `jobstart({rpc = true})` it receives the
-- "redraw" notifications a UI gets, which is what a screenshot is made from.

local uv = vim.uv
local mpack = vim.mpack

---@class shots.Client
---@field on_notification fun(method: string, args: any[])
---@field exited boolean
local Client = {}
Client.__index = Client

--- Buffer, window and tabpage handles arrive as ext types holding an integer.
local function handle(_, data)
    return mpack.decode(data)
end

---@param cmd string
---@param args string[]
---@param cwd? string
---@return shots.Client
function Client.spawn(cmd, args, cwd)
    local self = setmetatable({}, Client)
    self.exited = false
    self.stderr_output = {}
    self.on_notification = function() end
    self.session = mpack.Session({ unpack = mpack.Unpacker({ ext = { [0] = handle, [1] = handle, [2] = handle } }) })
    self.stdin = assert(uv.new_pipe())
    self.stdout = assert(uv.new_pipe())
    self.stderr = assert(uv.new_pipe())

    local process, err = uv.spawn(cmd, {
        args = args,
        cwd = cwd,
        stdio = { self.stdin, self.stdout, self.stderr },
    }, function()
        self.exited = true
        self.process:close()
    end)
    if not process then
        for _, pipe in ipairs({ self.stdin, self.stdout, self.stderr }) do
            pipe:close()
        end
        error(("can't start %s: %s"):format(cmd, err))
    end
    self.process = process

    self.stdout:read_start(function(read_err, data)
        if read_err or not data then
            return
        end
        local pos = 1
        while pos <= #data do
            local kind, id_or_cb, method_or_error, args_or_result
            kind, id_or_cb, method_or_error, args_or_result, pos = self.session:receive(data, pos)
            if kind == "notification" then
                self.on_notification(method_or_error, args_or_result)
            elseif kind == "response" then
                id_or_cb(method_or_error ~= mpack.NIL and method_or_error or nil, args_or_result)
            elseif kind == "request" then
                -- Nothing here serves requests; answer so the child doesn't hang.
                self.stdin:write(
                    self.session:reply(id_or_cb) .. mpack.encode("no such method") .. mpack.encode(mpack.NIL)
                )
            end
        end
    end)
    self.stderr:read_start(function(_, data)
        if data then
            self.stderr_output[#self.stderr_output + 1] = data
        end
    end)

    return self
end

--- Call an API method and wait for its result.
---@param method string
---@param ... any
---@return any
function Client:request(method, ...)
    local done, err, result = false, nil, nil
    local data = self.session:request(function(e, r)
        done, err, result = true, e, r
    end)
    self.stdin:write(data .. mpack.encode(method) .. mpack.encode({ ... }))
    local ok = vim.wait(30000, function()
        return done or self.exited
    end, 2)
    if not ok or not done then
        error(
            ("%s: %s\n%s"):format(
                method,
                self.exited and "the child Neovim exited" or "no answer in 30s",
                table.concat(self.stderr_output)
            ),
            2
        )
    end
    if err then
        error(("%s: %s"):format(method, type(err) == "table" and tostring(err[2]) or tostring(err)), 2)
    end
    if result == mpack.NIL then
        return nil
    end
    return result
end

function Client:close()
    if not self.exited then
        pcall(function()
            self.stdin:write(self.session:notify() .. mpack.encode("nvim_command") .. mpack.encode({ "qall!" }))
        end)
        vim.wait(3000, function()
            return self.exited
        end, 10)
        if not self.exited then
            self.process:kill("sigkill")
        end
    end
    for _, pipe in ipairs({ self.stdin, self.stdout, self.stderr }) do
        if not pipe:is_closing() then
            pipe:close()
        end
    end
end

return Client
