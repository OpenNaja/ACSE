-----------------------------------------------------------------------
--/  @file   Managers.ACSETestManager.lua
--/
--/  @brief  Smoke-test manager for the ACSE port to JWE3. ACSE injects it
--/          into the start screen environment; it reports that it ran.
--/
--/  @see    https://github.com/OpenNaja/ACSE
-----------------------------------------------------------------------
local global   = _G
local api      = global.api
local require  = global.require
local Mutators = require("Environment.ModuleMutators")
local Database = require("Database.ACSETestLuaDatabase")

local ACSETestManager = module(..., Mutators.Manager())

ACSETestManager.Init = function(self, _tProperties, _tEnvironment)
    Database.Mark("startmanager", "[5] start screen manager OK")
end

ACSETestManager.Activate = function(self)
end

ACSETestManager.Deactivate = function(self)
end

ACSETestManager.Shutdown = function(self)
end

Mutators.VerifyManagerModule(ACSETestManager)
