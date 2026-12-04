-----------------------------------------------------------------------
--/  @file   Managers.ACSETestParkManager.lua
--/
--/  @brief  Smoke-test manager for the ACSE port to JWE3. ACSE injects it
--/          into the park environment; it reports that it ran and whether
--/          the ACSE Lua prefab was compiled, then spawns one entity with
--/          the ACSETestComponent custom component so the component can
--/          report back. The component destroys that entity again.
--/
--/  @see    https://github.com/OpenNaja/ACSE
-----------------------------------------------------------------------
local global     = _G
local api        = global.api
local pcall      = global.pcall
local require    = global.require
local Mutators   = require("Environment.ModuleMutators")
local TransformQ = global.tryrequire("TransformQ") or {}
local Database   = require("Database.ACSETestLuaDatabase")

local ACSETestParkManager = module(..., Mutators.Manager())

ACSETestParkManager.Init = function(self, _tProperties, _tEnvironment)
    self.bChecked = false
    Database.Mark("parkmanager", "[7] park manager OK")
end

ACSETestParkManager.Activate = function(self)
end

-- Prefabs are compiled when the world is configured, so act on the first
-- frame instead of in Init.
ACSETestParkManager.Advance = function(self, _nDeltaTime)
    if self.bChecked then
        return
    end
    self.bChecked = true
    pcall(function()
        if api.entity.FindPrefab("ACSETest_Prefab") ~= nil then
            Database.Mark("prefab", "[8] prefab compiled OK")
        end
    end)
    -- Report failures on screen too, so a missing [10] can be told apart
    -- from a spawning problem.
    local bOk, sErr = pcall(function()
        if api.entity.FindPrefab("ACSETest_ComponentPrefab") == nil then
            Database.Mark("componentprefab", "[10] FAILED: component prefab not compiled")
            return
        end
        local tTransform = TransformQ.Identity
        if global.type(tTransform) == "function" then
            tTransform = TransformQ.Identity()
        end
        api.entity.InstantiatePrefab("ACSETest_ComponentPrefab", "ACSETestEntity", nil, tTransform, nil, true, nil, nil)
    end)
    if not bOk then
        Database.Mark("componentspawn", "[10] FAILED: spawn error " .. global.string.sub(global.tostring(sErr), 1, 120))
    end
end

ACSETestParkManager.Deactivate = function(self)
end

ACSETestParkManager.Shutdown = function(self)
end

Mutators.VerifyManagerModule(ACSETestParkManager)
