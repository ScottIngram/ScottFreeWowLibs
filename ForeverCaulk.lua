-- ForeverCaulk.lua
-- functions etc that exist in Retail but are missing from Forever.

-------------------------------------------------------------------------------
-- Module Loading
-------------------------------------------------------------------------------

local ADDON_NAME, ADDON_NAMESPACE = ...
ADDON_NAMESPACE.Wormhole() -- Lua voodoo magic that replaces the current Global namespace with the addon's

if isForever() then

    -------------------------------------------------------------------------------
    -- Missing Functions
    -------------------------------------------------------------------------------

    GetSpecialization = GetSpecialization or function()
        local className, classFile, classId = UnitClass("player")
        return classId
    end

end
