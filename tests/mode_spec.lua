---@module 'luassert'

local env = require('render-markdown.lib.env')
local ui = require('render-markdown.core.ui')
local util = require('tests.util')

describe('mode', function()
    local get_mode = vim.fn.mode
    local mode ---@type string

    before_each(function()
        mode = 'n'
        ---@diagnostic disable-next-line: duplicate-set-field
        vim.fn.mode = function()
            return mode
        end
    end)

    after_each(function()
        vim.fn.mode = get_mode
        vim.cmd.only({ bang = true })
    end)

    ---@param buf integer
    ---@param expected boolean
    local function assert_rendered(buf, expected)
        local function rendered()
            local marks = vim.api.nvim_buf_get_extmarks(buf, ui.ns, 0, -1, {})
            return #marks > 0
        end
        vim.wait(1000, function()
            return rendered() == expected
        end)
        assert.same(expected, rendered())
    end

    it('of another window does not apply', function()
        util.setup.text({ '# Heading', '', '- item' }, {
            debounce = 0,
            -- scratch buffers render in all modes by default
            overrides = { buftype = { nofile = { render_modes = { 'n' } } } },
        })
        local buf, win = env.buf.current(), env.win.current()
        assert_rendered(buf, true)

        -- insert mode in another window, such as the prompt of a picker
        vim.cmd.new()
        mode = 'i'
        vim.api.nvim_exec_autocmds('BufLeave', { buffer = buf })
        vim.wait(50)
        assert_rendered(buf, true)

        -- entering the buffer without leaving insert mode
        vim.api.nvim_set_current_win(win)
        assert_rendered(buf, false)

        vim.cmd.wincmd('p')
        assert_rendered(buf, true)
    end)
end)
