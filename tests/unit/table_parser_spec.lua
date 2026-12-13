---@module 'luassert'

local Parser = require('render-markdown.parser.table')
local str = require('render-markdown.lib.str')

describe('table parser', function()
    it('distributes space largely evently', function()
        assert.same(
            { 8, 20, 20 },
            Parser.allocate({ 8, 20, 60 }, { 4, 4, 4 }, 48, {}, 1)
        )
        assert.same(
            { 4, 4, 3 },
            Parser.allocate({ 10, 10, 10 }, { 3, 3, 3 }, 11, {}, 1)
        )
        assert.same(
            { 4, 4, 4 },
            Parser.allocate({ 8, 20, 60 }, { 4, 4, 4 }, 12, {}, 1)
        )
        assert.same(
            { 8, 20, 60 },
            Parser.allocate({ 8, 20, 60 }, { 4, 4, 4 }, 100, {}, 1)
        )
        assert.same(nil, Parser.allocate({ 8, 20, 60 }, { 4, 4, 4 }, 11, {}, 1))
    end)

    it('gives width to the columns that make rows tall', function()
        local function cell(text)
            return Parser.units({ { text, 'Normal' } })
        end
        local long = 'one two three four five six seven eight nine ten'
        local cells = {
            { cell('aa bb'), cell('cc dd'), cell(long) },
            { cell('ee ff'), cell('gg hh'), cell(long) },
        }
        -- evenly shared: 14 each, so the long cell wraps to 5 lines
        local widths = Parser.allocate({ 7, 7, 51 }, { 3, 3, 3 }, 42, cells, 1)
        assert.same({ 7, 7, 28 }, widths)
        local lines = Parser.count(cells[1][3], widths[3] - 2)
        assert.same(2, lines)
    end)

    it('counts lines and split words', function()
        local units = Parser.units({ { 'abc defghij', 'Normal' } })
        assert.same({ 2, 0 }, { Parser.count(units, 7) })
        assert.same({ 3, 1 }, { Parser.count(units, 5) })
        assert.same({ 1, 0 }, { Parser.count({}, 5) })
    end)

    it('breaks at word and token without losing highlights', function()
        local units = Parser.units({
            { 'abc def ', 'Normal' },
            { 'abcdefghij', 'String' },
        })
        assert.same({
            { { 'abc def', 'Normal' } },
            { { 'abcdefg', 'String' } },
            { { 'hij', 'String' } },
        }, Parser.wrap(units, 7))
    end)

    it('keeps composing characters and wide glyphs intact', function()
        local text = 'é行👩‍💻🇺🇸👍🏽'
        local units = Parser.units({ { text, 'String' } })
        local _, minimum = Parser.measure(units)
        local wrapped = Parser.wrap(units, minimum)
        local joined = ''
        for _, line in ipairs(wrapped) do
            assert.is_true(str.line_width(line) <= minimum)
            for _, chunk in ipairs(line) do
                joined = joined .. chunk[1]
            end
        end
        assert.same(text, joined)
        assert.same('é', units[1].text)
        assert.same('行', units[2].text)
    end)

    it('aligns each fragment including empty cells', function()
        local line = { { 'ab', 'String' } }
        assert.same(
            { { '   ', 'Normal' }, { 'ab', 'String' }, { ' ', 'Normal' } },
            Parser.align(line, 6, 'right', 1, 'Normal')
        )
        assert.same(
            { { '  ', 'Normal' }, { 'ab', 'String' }, { '  ', 'Normal' } },
            Parser.align(line, 6, 'center', 1, 'Normal')
        )
        assert.same(
            { { ' ', 'Normal' }, { '     ', 'Normal' } },
            Parser.align({}, 6, 'left', 1, 'Normal')
        )
        assert.same({ {} }, Parser.wrap({}, 1))
    end)
end)
