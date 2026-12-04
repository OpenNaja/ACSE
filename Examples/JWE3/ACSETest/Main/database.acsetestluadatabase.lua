-----------------------------------------------------------------------
--/  @file   Database.ACSETestLuaDatabase.lua
--/
--/  @brief  Smoke-test mod for the ACSE port to Jurassic World Evolution 3.
--/
--/          Every ACSE feature this mod exercises appends one line to the
--/          game version string shown on the main menu, because JWE3 retail
--/          builds do not write a Lua log. Expected lines, in order:
--/
--/            [1] database   - ACSE found this mod's LuaDatabase
--/            [2] managers   - ACSE asked this mod for managers
--/            [3] prefabs    - ACSE asked this mod for prefabs
--/            [4] commands   - ACSE registered a shell command
--/            [5] start mgr  - custom manager ran on the start screen
--/            [6] hook       - a Lua hook fired (Windows.PauseMenu)
--/            [7] park mgr   - custom manager ran inside a park
--/            [8] prefab     - a Lua prefab was compiled in the park
--/            [9] component init      - ACSE built the custom component
--/            [10] component on entity - the component reached an entity
--/            [11] component advance  - the component gets frame updates
--/
--/          [6] to [11] only appear after loading a park and going back
--/          to the main menu.
--/
--/  @see    https://github.com/OpenNaja/ACSE
-----------------------------------------------------------------------
local global   = _G
local api      = global.api
local pairs    = global.pairs
local type     = global.type
local tostring = global.tostring
local pcall    = global.pcall
local table    = global.table

local ACSETestLuaDatabase = module(...)

-- @brief Appends a status line to the version string only once per key.
ACSETestLuaDatabase.Mark = function(sKey, sText)
    pcall(function()
        global.ACSETest_tDone = global.ACSETest_tDone or {}
        if global.ACSETest_tDone[sKey] then
            return
        end
        global.ACSETest_tDone[sKey] = true
        if api.acse and api.acse.tAppendToVersionString then
            table.insert(api.acse.tAppendToVersionString, {text = "ACSETest " .. sText, sep = "\n"})
        end
        if api.debug and api.debug.Trace then
            api.debug.Trace("ACSETest " .. sText)
        end
    end)
end

local Mark = ACSETestLuaDatabase.Mark

-- @brief Registers this mod in the database loading process
ACSETestLuaDatabase.AddContentToCall = function(_tContentToCall)
    table.insert(_tContentToCall, ACSETestLuaDatabase)
end

-- @brief Database init, called once ACSE and the game databases are loading
ACSETestLuaDatabase.Init = function()
    Mark("database", "[1] database OK")
end

ACSETestLuaDatabase.Setup = function()
end

ACSETestLuaDatabase.Shutdown = function()
end

ACSETestLuaDatabase.ShutdownForReInit = function()
end

-- @brief Custom managers, injected per environment
ACSETestLuaDatabase.tManagers = {
    ["Environments.StartScreenEnvironment"] = {
        ["Managers.ACSETestManager"] = {},
    },
    ["Environments.ParkEnvironment"] = {
        ["Managers.ACSETestParkManager"] = {},
    },
}

ACSETestLuaDatabase.AddLuaManagers = function(_fnAdd)
    Mark("managers", "[2] managers OK")
    for sEnvironment, tParams in pairs(ACSETestLuaDatabase.tManagers) do
        _fnAdd(sEnvironment, tParams)
    end
end

-- @brief Custom prefab, compiled by ACSE when a park world is configured
ACSETestLuaDatabase.AddLuaPrefabs = function(_fnAdd)
    Mark("prefabs", "[3] prefabs OK")
    _fnAdd("ACSETest_Prefab", {
        Components = {
            Transform = {},
        },
    })
    -- Carries the custom component; ACSE moves it under
    -- StandaloneScenerySerialisation when compiling.
    _fnAdd("ACSETest_ComponentPrefab", {
        Components = {
            Transform = {},
            ACSETestComponent = {},
        },
    })
end

-- @brief Custom Lua component, built by ACSE's component manager in a park
ACSETestLuaDatabase.AddLuaComponents = function(_fnAdd)
    _fnAdd("ACSETestComponent", "Components.ACSETestComponent")
end

-- @brief Custom shell command (only usable with a debug console)
ACSETestLuaDatabase.AddLuaCommands = function(_fnAdd)
    _fnAdd("ACSETestEcho", {
        function(tEnv, tArgs)
            return true, "ACSETest OK"
        end,
        "Replies ACSETest OK when the ACSETest mod is loaded.\n",
    })
    Mark("commands", "[4] commands OK")
end

-- @brief Lua hook, runs when the game first requires the pause menu
ACSETestLuaDatabase.AddLuaHooks = function(_fnAdd)
    _fnAdd("Windows.PauseMenu", function(tModule)
        if type(tModule) == "table" then
            Mark("hook", "[6] hook OK")
        end
    end)
end
