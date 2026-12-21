local ui = require('render-markdown.core.ui')

describe('decorator reset', function()
    it('cancels both queued and debounced callbacks', function()
        local buf = vim.api.nvim_create_buf(false, true)
        local decorator = ui.get(buf)
        local calls = 0
        decorator:schedule(true, 30, function()
            calls = calls + 1
        end)
        decorator:schedule(true, 30, function()
            calls = calls + 1
        end)
        ui.setup()
        vim.wait(100)
        assert.are.equal(0, calls)
        vim.api.nvim_buf_delete(buf, { force = true })
    end)
end)
