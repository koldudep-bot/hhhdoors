-- language: Luau, file: loader.luau, target: Roblox executor
local BASE = "https://raw.githubusercontent.com/koldudep-bot/hhhdoors/main/"

local GAMES = {
    [2440500124] = "doors",                    -- DOORS
    [5677613211] = "eat_the_world",            -- Eat the World
    [7882785167] = "enfosi",                   -- Enfosi
    [3647333358] = "evade",                    -- Evade
    [2802559498] = "monday_morning_misery",    -- Monday Morning Misery
    [1310079979] = "princess_tycoon",          -- Princess Tycoon
    [6739698191] = "violent_district",         -- Violence District
}

local file = GAMES[game.GameId]
if not file then
    warn("[loader] no script for universe " .. game.GameId)
    return
end

loadstring(game:HttpGet(BASE .. file .. ".luau"))()
