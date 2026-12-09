-- "Suggest a move": in 1-player mode, on the human's turn, the engine's Hard
-- search marks an empty cell for the human's side, without playing it. It is
-- never offered when the game is over, against a second human, or on the
-- AI's turn, and a new game, an undo or a played move drops it, even one
-- still being worked out.
local DIR = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"
package.path = DIR .. "?.lua;" .. package.path

describe("Hex suggest a move", function()
    local saved = {}
    local Screen, Board, AI
    local saved_scale

    -- Every other module is a stub: any field is another stub, and calling
    -- one returns its last argument, so Class:extend{} returns its table
    -- and _("x") returns "x".
    local function stub()
        return setmetatable({}, {
            __index = function(t, k) local s = stub(); rawset(t, k, s); return s end,
            __call  = function(_, a, b) if b ~= nil then return b end return a end,
        })
    end
    -- LuaJIT's table.new stays missing (the engines fall back to {}).
    local function stubSearcher(name)
        if name == "table.new" then return "\n\tno table.new" end
        return function() return stub() end, name
    end

    setup(function()
        for k, v in pairs(package.loaded) do saved[k] = v end
        for k in pairs(saved) do
            if type(k) == "string" and k:sub(1, #DIR) == DIR then package.loaded[k] = nil end
        end
        for _, name in ipairs{ "screen_base", "menu_helper", "i18n", "grid_widget_base",
                                "ui/uimanager", "hex_grid" } do
            package.loaded[name] = stub()
        end
        local searchers = package.searchers or package.loaders
        searchers[#searchers + 1] = stubSearcher
        Screen = dofile(DIR .. "screen.lua")
        Board = package.loaded[DIR .. "board"]
        AI = package.loaded[DIR .. "ai"]
        -- Hard's CPU-time cap at a hundredth: the specs stay fast.
        saved_scale = AI.time_scale
        AI.time_scale = 0.01
    end)

    teardown(function()
        AI.time_scale = saved_scale
        local searchers = package.searchers or package.loaders
        for i = #searchers, 1, -1 do
            if searchers[i] == stubSearcher then table.remove(searchers, i) end
        end
        for k in pairs(package.loaded) do
            if saved[k] == nil then package.loaded[k] = nil end
        end
        for k, v in pairs(saved) do package.loaded[k] = v end
    end)

    local function newWidget(self)
        return { refresh = function() end, suggestion = self.suggestion }
    end

    -- A screen on a fresh game of the smallest size (methods it does not
    -- define do nothing); deferred actions queue up in `pending` until run
    -- by hand, and cancelScheduled drops them as ScreenBase does.
    local function newScreen(settings)
        settings = settings or {}
        settings.size = settings.size or 7
        local scr = setmetatable({
            plugin = {
                getSetting  = function(_, k, d) if settings[k] == nil then return d end return settings[k] end,
                saveSetting = function(_, k, v) settings[k] = v end,
                saveState   = function() end,
            },
            pending      = {},
            schedule     = function(self, _, fn) self.pending[#self.pending + 1] = fn end,
            cancelScheduled = function(self) self.pending = {} end,
            buildLayout  = function(self) self.board_widget = newWidget(self) end,
            updateStatus = function(self, msg)
                if not msg and self.suggestion then msg = "Suggested move highlighted" end
                self.status = msg
            end,
        }, { __index = function(_, k)
            if Screen[k] ~= nil then return Screen[k] end
            -- Plain fields the screen keeps; anything else is a method that does nothing.
            if k == "suggestion" or k == "_suggest_seq" or k == "ai_pending" or k == "status"
                or k == "board_widget" or k == "board" then
                return nil
            end
            return function() end
        end })
        scr:onNewGame()
        return scr
    end

    -- Runs what is deferred, and what that defers in turn (the AI's move).
    local function runPending(scr)
        while #scr.pending > 0 do
            local list = scr.pending
            scr.pending = {}
            for _, fn in ipairs(list) do fn() end
        end
    end

    local function tap(scr, i)
        scr:onCellAction(scr.board:rc(i))
    end

    local function snapshot(b)
        local t = {}
        for i, v in pairs(b.cells) do t[i] = v end
        return { cells = t, turn = b.turn, n = #b.history }
    end

    it("marks an empty cell for the human's side and does not play it", function()
        for _, color in ipairs{ Board.BLACK, Board.WHITE } do
            local scr = newScreen{ player_color = color }
            runPending(scr)   -- the AI opens when the human plays White
            assert.equals(color, scr.board.turn)
            local before = snapshot(scr.board)
            scr:onSuggest()
            assert.equals("Thinking…", scr.status)
            assert.is_nil(scr.suggestion)
            runPending(scr)
            local m = scr.suggestion
            assert.is_table(m)
            assert.equals(Board.EMPTY or 0, scr.board.cells[m.cell])
            assert.same(m, scr.board_widget.suggestion)
            assert.same(before, snapshot(scr.board))
            assert.equals("Suggested move highlighted", scr.status)
        end
    end)

    it("is not offered when the game is over, against a human, or on the AI's turn", function()
        local scr = newScreen{ players = 2 }
        assert.is_false(scr:canSuggest())
        scr:onSuggest()
        assert.equals(0, #scr.pending)

        scr = newScreen{ player_color = Board.WHITE }  -- Black, the AI, opens
        assert.is_false(scr:canSuggest())

        scr = newScreen()
        scr.board.status = "won"
        assert.is_false(scr:canSuggest())
        scr:onSuggest()
        assert.equals(0, #scr.pending)
    end)

    it("is dropped by a new game, even while being worked out", function()
        local scr = newScreen()
        scr:onSuggest()
        local stale = scr.pending[1]
        scr:onNewGame()
        assert.equals(0, #scr.pending)
        stale()   -- an action that ran anyway must not mark the new game
        assert.is_nil(scr.suggestion)

        scr:onSuggest()
        runPending(scr)
        assert.is_table(scr.suggestion)
        scr:onNewGame()
        assert.is_nil(scr.suggestion)
        assert.is_nil(scr.board_widget.suggestion)
    end)

    it("is dropped by an undo, even while being worked out", function()
        local scr = newScreen()
        scr:onSuggest()
        runPending(scr)
        tap(scr, scr.suggestion.cell)          -- the human plays it...
        assert.is_nil(scr.suggestion)
        assert.equals(1, #scr.board.history)
        runPending(scr)                        -- ...and the AI replies
        assert.equals(2, #scr.board.history)
        scr:onSuggest()
        local stale = scr.pending[1]
        scr:onUndo()
        assert.equals(0, #scr.board.history)
        assert.equals(0, #scr.pending)
        stale()
        assert.is_nil(scr.suggestion)
        assert.is_nil(scr.board_widget.suggestion)
    end)

    it("weighs the swap when the swap rule offers it", function()
        local scr = newScreen{ player_color = Board.WHITE, swap_rule = true }
        runPending(scr)   -- the AI opens
        assert.is_true(scr.board:canSwap())
        scr:onSuggest()
        runPending(scr)
        local m = scr.suggestion
        assert.is_table(m)
        assert.is_true(m.swap or scr.board.cells[m.cell] == Board.EMPTY)
        assert.equals(1, #scr.board.history)
        scr:onSwap()
        assert.is_nil(scr.suggestion)
    end)

end)
