-- A zoomed board (common/board_zoom.lua) brings the AI's stone and a
-- suggested move into view, as Go does. Hex cells are indexed row by row; locate takes (r, c).
local DIR = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"

describe("zoom follows the AI and suggestions", function()
    local saved = {}

    local function stub()
        return setmetatable({}, {
            __index = function(t, k) local s = stub(); rawset(t, k, s); return s end,
            __call  = function(_, a, b) if b ~= nil then return b end return a end,
        })
    end

    local function stubSearcher(name)
        return function() return stub() end, name
    end

    setup(function()
        saved.path = package.path
        saved.loaded = {}
        for k, v in pairs(package.loaded) do saved.loaded[k] = v end
        for k in pairs(saved.loaded) do
            if type(k) == "string" and k:sub(1, #DIR) == DIR then package.loaded[k] = nil end
        end
        for _, name in ipairs({ "device", "screen_base", "menu_helper", "i18n", "board_zoom" }) do
            package.loaded[name] = stub()
        end
        package.loaded["ui/widget/container/inputcontainer"] = {
            extend = function(base, t) return setmetatable(t or {}, { __index = base }) end,
        }
        package.loaded["ui/uimanager"] = setmetatable({}, { __index = function() return function() end end })
        -- The engine: its move is the test's.
        package.loaded[DIR .. "ai"] = { chooseMove = function() return { cell = 3 * 11 + 5 } end }
        local searchers = package.searchers or package.loaders
        searchers[#searchers + 1] = stubSearcher
    end)

    teardown(function()
        local searchers = package.searchers or package.loaders
        for i = #searchers, 1, -1 do
            if searchers[i] == stubSearcher then table.remove(searchers, i) end
        end
        for k in pairs(package.loaded) do
            if saved.loaded[k] == nil then package.loaded[k] = nil end
        end
        for k, v in pairs(saved.loaded) do package.loaded[k] = v end
        package.path = saved.path
    end)

    local function noop() end

    it("reveals the AI's stone and the suggested cell", function()
        local Screen = dofile(DIR .. "screen.lua")
        local Board = package.loaded[DIR .. "board"]
        local revealed = {}
        local board = Board:new{ n = 11 }
        local scr = setmetatable({
            board = board,
            board_widget = { refresh = noop },
            board_zoom = { reveal = function(_, r, c) revealed[#revealed + 1] = { r, c } end },
            plugin = { saveState = noop, getSetting = function(_, k, d)
                if k == "players" then return 1 end
                if k == "player_color" then return 2 end -- the human plays second
                return d
            end },
            ai_pending = false,
            updateStatus = noop,
            serializeState = noop,
            schedule = function(_, _delay, fn) fn() end,
        }, { __index = function(_, k) return Screen[k] or noop end })
        scr:triggerAI()
        assert.are.same({ 4, 5 }, revealed[1])
        -- The human's turn now: a suggestion moves the view too.
        scr.findSuggestion = function() return { r = 9, c = 2, cell = 8 * 11 + 2 } end
        scr:showSuggestion()
        assert.are.same({ 9, 2 }, revealed[2])
    end)
end)
