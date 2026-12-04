-----------------------------------------------------------------------
--/  @file   Components.ACSETestComponent.lua
--/
--/  @brief  Smoke-test custom Lua component for the ACSE port to JWE3.
--/          ACSE's StandaloneScenerySerialisation component manager
--/          constructs it in a park. It reports:
--/
--/            [9]  component init     - ACSE built and initialised it
--/            [10] component on entity - it was added to an entity
--/            [11] component advance  - it receives per-frame updates
--/
--/          The test entity created by ACSETestParkManager is destroyed
--/          on the first Advance after it gets the component, so nothing
--/          is left in the park.
--/
--/  @see    https://github.com/OpenNaja/ACSE
-----------------------------------------------------------------------
local global   = _G
local api      = global.api
local pairs    = global.pairs
local ipairs   = global.ipairs
local pcall    = global.pcall
local require  = global.require
local Object   = require("Common.object")
local Base     = require("LuaComponentManagerBase")
local Database = require("Database.ACSETestLuaDatabase")

local ACSETestComponent = module(..., Object.subclass(Base))

-- No public API: ACSE only exposes components with a non-empty tAPI.
ACSETestComponent.tAPI = {}

ACSETestComponent.Init = function(self, _tWorldAPIs)
    self.tEntities = {}
    Database.Mark("componentinit", "[9] component init OK")
end

ACSETestComponent.Configure = function(self)
end

ACSETestComponent.AddComponentsToEntities = function(self, _tArrayOfEntityIDAndParams)
    for _, tEntry in ipairs(_tArrayOfEntityIDAndParams) do
        self.tEntities[tEntry.entityID] = true
        Database.Mark("componententity", "[10] component on entity OK")
    end
    return true
end

ACSETestComponent.RemoveComponentFromEntities = function(self, _tEntitiesArray)
    for _, nEntityID in ipairs(_tEntitiesArray) do
        self.tEntities[nEntityID] = nil
    end
end

ACSETestComponent.Advance = function(self, _nDeltaTime, _nUnscaledDeltaTime)
    Database.Mark("componentadvance", "[11] component advance OK")
    -- Remove the test entities; DestroyEntity triggers RemoveComponentFromEntities.
    for nEntityID, _ in pairs(self.tEntities) do
        self.tEntities[nEntityID] = nil
        pcall(api.entity.DestroyEntity, nEntityID)
    end
end

ACSETestComponent.OnWorldActivation = function(self)
end

ACSETestComponent.OnWorldDeactivation = function(self)
end

ACSETestComponent.Shutdown = function(self)
    self.tEntities = {}
end
