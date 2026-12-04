local global = _G
local api = global.api
local DatabaseConfig = module(...)

-- ACSETest ships no FDB databases; this file only mirrors the Init.ovl
-- layout JWE3 content packs use.
local tConfig = {
    tLoad = {},
    tCreateAndMerge = {},
}

DatabaseConfig.GetDatabaseConfig = function()
    return tConfig
end
