-- The review screenshots. Each scene is one Neovim session; `n` drives it
-- (see Session in scripts/shots.lua) and `n:shot(name)` writes shots/<name>.png.

--- Lua run in the Neovim under test: true once rust-analyzer has coloured the
--- buffer and `cargo check` has reported.
local rust_ready = [[
  local tokens = vim.lsp.semantic_tokens.get_at_pos(0, 6, 6)
  return tokens ~= nil and #tokens > 0 and #vim.diagnostic.get(0) >= 3
]]

-- Keep the enclosing method pinned above the assignment and the derives in view.
local function focus_shift(n)
    n:cmd("call search('self.gear = Some')")
    n:cmd("normal! 5kzt5j16|")
    n:see("impl<'a> Drive for Car<'a> {")
    n:see("#[derive(Debug, Clone, PartialEq, Eq)]")
end

---@type shots.Scene[]
return {
    {
        -- Rust with semantic tokens, diagnostics, Git signs, context and completion.
        name = "rust",
        cwd = "rust",
        rows = 42,
        opts = { lsp = true },
        run = function(n)
            n:cmd("edit src/main.rs")
            n:wait("rust-analyzer", rust_ready, 180000)
            n:settle(600)
            n:cmd("normal! gg7G")
            n:shot("rust")

            -- The cursor line, the context of the enclosing items, and inlay hints.
            n:cmd("set cursorline")
            n:lua("vim.lsp.inlay_hint.enable(true, { bufnr = 0 })")
            focus_shift(n)
            -- rust-analyzer can return syntax-only tokens while indexing.
            n:wait(
                "Rust trait and async highlights",
                [[
                local function marked(pattern, modifier)
                    local row, col = unpack(vim.fn.searchpos(pattern, "nw"))
                    if row == 0 then return false end
                    for _, token in ipairs(vim.lsp.semantic_tokens.get_at_pos(0, row - 1, col - 1) or {}) do
                        if token.modifiers[modifier] then return true end
                    end
                    return false
                end
                return marked("clone()", "trait") and marked("warm_up", "async")
            ]]
            )
            n:sleep(800)
            n:shot("rust-context")
            n:lua("vim.lsp.inlay_hint.enable(false, { bufnr = 0 })")
            n:cmd("set nocursorline")

            -- Diagnostic signs, underlines and a float.
            n:cmd("normal! Gzb")
            n:lua([[
        local line = vim.fn.search("missing(speed)", "w")
        vim.api.nvim_win_set_cursor(0, { line, 4 })
      ]])
            n:settle() -- a float opened before the cursor's move is seen closes at once
            n:lua([[vim.diagnostic.open_float({ scope = "cursor", border = "rounded", source = "if_many" })]])
            n:see("cannot find function")
            n:shot("rust-diagnostics")

            -- The same with virtual text, and a hover float.
            n:lua([[
        vim.diagnostic.config({ virtual_text = true })
        local line = vim.fn.search("Car::new", "w")
        vim.api.nvim_win_set_cursor(0, { line, 23 })
        vim.lsp.buf.hover({ border = "rounded" })
      ]])
            n:see("pub fn new")
            n:shot("rust-hover")
            n:lua("vim.diagnostic.config({ virtual_text = false })")
            n:keys("<Esc>")

            -- Completion: the menu, the selected row and its documentation.
            n:lua([[
        local line = vim.fn.search("car.rpm = ", "w")
        vim.api.nvim_win_set_cursor(0, { line, 0 })
      ]])
            n:keys("ocar.sh")
            n:wait("the completion menu", [[return require("blink.cmp").is_menu_visible()]], 20000)
            n:sleep(400)
            n:keys("<C-j>")
            n:sleep(400)
            n:keys("<C-Space>")
            n:wait(
                "the documentation",
                [[
        local blink = require("blink.cmp")
        return blink.is_menu_visible() and blink.is_documentation_visible()
      ]],
                10000
            )
            n:see("should_shift")
            n:shot("blink")
            n:keys("<Esc>")
        end,
    },

    {
        -- Treesitter alone: what a buffer looks like before a language server attaches.
        name = "syntax",
        run = function(n)
            n:cmd("edit rust/src/main.rs")
            n:cmd("normal! 30Gzt")
            n:cmd("normal! 45G")
            n:shot("rust-treesitter")
            n:cmd("edit sample.lua")
            n:shot("lua")
            n:cmd("edit Garage.sol")
            n:shot("solidity")
            n:cmd("edit sample.py")
            n:shot("python")
        end,
    },

    {
        name = "ui",
        run = function(n)
            n:cmd("edit rust/src/main.rs")
            n:cmd("normal! 40G")

            n:lua("Snacks.picker.files()")
            n:see("sample.py")
            n:keys("sa")
            n:settle(500)
            n:shot("picker")
            n:keys("<Esc>")
            n:keys("<Esc>")

            n:lua("Snacks.explorer({ layout = { layout = { position = 'right' } } })")
            n:see("Garage.sol")
            n:shot("explorer")
            n:keys("q")
            n:settle()

            n:keys("<Space>")
            n:see("Search")
            n:shot("which-key")
            n:keys("<Esc>")

            -- Search matches, a Visual selection, a closed fold and a matched bracket.
            n:cmd("set hlsearch cursorline")
            n:cmd("normal! 56G")
            n:cmd("normal! zfap")
            n:cmd("normal! 40Gzt")
            n:keys("/Gear<CR>")
            n:settle()
            -- The selection takes in a comment, the hardest colour to read on it.
            n:cmd([[call search("Whether to shift")]])
            n:keys("V2j")
            n:shot("search-visual")
            n:keys("<Esc>")
            n:cmd("set nohlsearch nocursorline")

            -- The command line's own popup menu, and messages.
            n:keys(":colorscheme <Tab>")
            n:settle()
            n:shot("cmdline")
            n:keys("<Esc>")

            n:lua([[
        vim.notify("rust-analyzer: failed to load workspace", vim.log.levels.ERROR, { title = "LSP" })
        vim.notify("3 crates are out of date", vim.log.levels.WARN, { title = "crates.nvim" })
        vim.notify("Wrote src/main.rs", vim.log.levels.INFO, { title = "Elegy" })
        local progress = require("fidget.progress")
        local indexing = progress.handle.create({ title = "Indexing", message = "12/40 (core)", percentage = 30, lsp_client = { name = "rust-analyzer" } })
        vim.defer_fn(function() indexing:finish() end, 15000)
        local done = progress.handle.create({ title = "cargo check", message = "elegy-sample", lsp_client = { name = "rust-analyzer" } })
        done:finish()
      ]])
            n:see("3 crates are out of date")
            n:see("Indexing")
            n:shot("notifications")
            n:lua("Snacks.notifier.hide()")

            n:lua([[
        local harpoon = require("harpoon")
        vim.cmd("edit sample.lua")
        harpoon:list():add()
        vim.cmd("edit Garage.sol")
        harpoon:list():add()
        vim.cmd("edit rust/src/main.rs")
        harpoon:list():add()
        harpoon:extend(require("harpoon.extensions").builtins.highlight_current_file())
        harpoon.ui:toggle_quick_menu(harpoon:list())
      ]])
            n:shot("harpoon")
            n:keys("q")
        end,
    },

    -- Show a document highlight response while a real snippet is active.
    {
        name = "editing",
        plain = true,
        cols = 64,
        rows = 12,
        opts = { cursorline = true },
        run = function(n)
            n:cmd("set noshowcmd")
            n:lua([[
                vim.api.nvim_buf_set_name(0, "shift.rs")
                vim.api.nvim_buf_set_lines(0, 0, -1, false, {
                    "fn main() {",
                    "    let mut gear = 1;",
                    "    let previous = gear;",
                    "    if gear < 6 {",
                    "        gear += 1;",
                    "    }",
                    "    ",
                    "}",
                })
                vim.cmd("setfiletype rust")
                local kind = vim.lsp.protocol.DocumentHighlightKind
                local function ref(row, k)
                    local col = vim.fn.getline(row):find("gear") - 1
                    return { kind = k, range = {
                        start = { line = row - 1, character = col },
                        ["end"] = { line = row - 1, character = col + 4 },
                    } }
                end
                vim.lsp.util.buf_highlight_references(0, {
                    ref(2, kind.Text), ref(3, kind.Read), ref(4, kind.Read), ref(5, kind.Write),
                }, "utf-8")
                vim.api.nvim_win_set_cursor(0, { 7, 0 })
            ]])
            n:keys("A")
            n:lua([[vim.snippet.expand('println!("${1:shift} {} to {}", ${2:previous}, ${3:gear});$0')]])
            n:see("shift {} to {}")
            n:shot("editing")
        end,
    },

    -- Native lists, commit syntax and inline word diffs on sample buffers.
    {
        name = "review",
        plain = true,
        cols = 94,
        rows = 23,
        run = function(n)
            n:cmd("edit rust/src/main.rs")
            n:cmd("normal! Gzb")
            n:cmd("call search('let speed', 'b')")
            n:lua([[
                local buf = vim.api.nvim_get_current_buf()
                local function item(pattern, token, kind, text)
                    local row = vim.fn.search(pattern, "nw")
                    local first, last = vim.fn.getline(row):find(token, 1, true)
                    return { bufnr = buf, lnum = row, col = first, end_col = last + 1, type = kind, text = text }
                end
                vim.fn.setqflist({}, " ", { title = "Diagnostics", idx = 2, items = {
                    item("let unused", "unused", "W", "unused variable: unused"),
                    item("let speed", "car.rpm as f64 * 0.031", "E", "expected u32, found f64"),
                    item("missing(speed)", "missing", "E", "cannot find function missing"),
                    item("car.rpm =", "0x1D4C", "I", "0x1D4C is 7500 in decimal"),
                } })
                local diagnostics = vim.diagnostic.fromqflist(vim.fn.getqflist())
                vim.diagnostic.set(vim.api.nvim_create_namespace("review"), buf, diagnostics)
            ]])
            n:cmd("copen 4")
            n:cmd("wincmd p")
            n:see("expected u32")
            n:shot("quickfix")
            n:cmd("cclose")
            n:cmd("enew")
            n:cmd("file COMMIT_EDITMSG")
            n:lua([[
                vim.api.nvim_buf_set_lines(0, 0, -1, false, {
                    "Adjust the shift point to allow for higher engine speeds",
                    "",
                    "Leave enough headroom for the next gear.",
                    "",
                    "# On branch tuning",
                    "# Changes to be committed:",
                    "#\tmodified:   rust/src/main.rs",
                    "#\tnew file:   rust/src/gear.rs",
                    "#",
                    "# Changes not staged for commit:",
                    "#\tmodified:   notes.md",
                    "#",
                    "# Unmerged paths:",
                    "#\tboth modified:   Garage.sol",
                    "#",
                    "# Untracked files:",
                    "#\tsample.py",
                })
            ]])
            n:cmd("setfiletype gitcommit")
            n:cmd("normal! 3G")
            n:see("Changes to be committed")
            n:shot("gitcommit")
        end,
    },

    {
        name = "diff",
        plain = true,
        cols = 102,
        rows = 16,
        run = function(n)
            n:lua([[
                local function version(name, lines)
                    vim.api.nvim_buf_set_name(0, name)
                    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
                    vim.cmd("setfiletype rust")
                    vim.cmd("diffthis")
                    vim.wo.foldenable = false
                end
                vim.opt.diffopt:append("inline:word")
                version("before.rs", {
                    "const LIMIT: u32 = 7_000;",
                    "",
                    "fn shift(rpm: u32) -> bool {",
                    "    rpm >= LIMIT",
                    "}",
                    "",
                    "fn main() {",
                    "    let rpm = 7100;",
                    "    // Show the current speed.",
                    "    println!(\"{rpm}\");",
                    "}",
                })
                vim.cmd("rightbelow vnew")
                version("after.rs", {
                    "const LIMIT: u32 = 7_500;",
                    "",
                    "fn shift(rpm: u32) -> bool {",
                    "    // Shift before the limiter.",
                    "    rpm >= LIMIT - 250",
                    "}",
                    "",
                    "fn main() {",
                    "    let rpm = 7250;",
                    "    println!(\"{rpm}\");",
                    "}",
                })
                vim.cmd("diffupdate")
            ]])
            n:see("Shift before the limiter")
            n:shot("diff")
        end,
    },

    {
        name = "git",
        run = function(n)
            n:cmd("edit rust/src/main.rs")
            n:wait("gitsigns", [[return vim.b.gitsigns_status_dict ~= nil]], 10000)
            n:lua([[require("gitsigns").toggle_current_line_blame(true)]])
            n:cmd("normal! gg7G")
            n:settle(1200)
            n:lua([[require("gitsigns").preview_hunk_inline()]])
            n:settle(600)
            n:shot("gitsigns")
            n:lua([[require("gitsigns").toggle_current_line_blame(false)]])

            n:cmd("Neogit")
            n:see("Unstaged changes", 15000)
            n:settle(500)
            n:lua([[vim.fn.search("main.rs")]])
            n:keys("<Tab>")
            n:settle(800)
            n:shot("neogit")
            n:keys("q")
            n:settle()

            n:cmd("DiffviewOpen")
            n:see("Changes", 15000)
            n:settle(1200)
            n:shot("diffview")
            n:cmd("DiffviewClose")
        end,
    },

    {
        name = "markdown",
        run = function(n)
            n:cmd("edit notes.md")
            n:settle(800)
            n:shot("markview")
            n:cmd("Markview disable")
            n:shot("markdown")
        end,
    },

    {
        -- Use the inactive pane colour to make any opaque regions stand out.
        name = "transparent",
        opts = { elegy = { transparent = true } },
        run = function(n)
            n.terminal_bg = n:lua("return require('elegy').palette().bg_dim")
            n:cmd("edit rust/src/main.rs")
            focus_shift(n)
            n:shot("transparent")
            n:lua("Snacks.picker.files()")
            n:see("sample.py")
            n:settle(500)
            n:shot("transparent-picker")
            n:keys("<Esc>")
        end,
    },

    {
        -- The 16 terminal colours, in a :terminal.
        name = "terminal",
        plain = true,
        rows = 16,
        cols = 84,
        run = function(n)
            n:cmd("set laststatus=0 nonumber norelativenumber signcolumn=no")
            n:lua(
                [[vim.cmd.terminal({ args = { "sh", vim.fs.joinpath(vim.env.ELEGY_ROOT, "scripts/shots/ansi.sh") } })]]
            )
            n:see("bright")
            n:shot("terminal")
        end,
    },
}
