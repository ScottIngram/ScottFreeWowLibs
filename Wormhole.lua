-- Wormhole
-- Lua voodoo magic that replaces the current Global namespace with the ADDON_VARS object (or the incoming table arg, if any)

local _, ADDON_SYMBOL_TABLE = ...

function ADDON_SYMBOL_TABLE.Wormhole(tableToPenetrate, parent, distance)
    -- Step 1 - establish inheritance
    if not tableToPenetrate then
        tableToPenetrate = ADDON_SYMBOL_TABLE
    end
    if not parent then
        if tableToPenetrate == ADDON_SYMBOL_TABLE then
            parent = _G
        else
            parent = ADDON_SYMBOL_TABLE -- can I automatically get the parent to "table" ?
        end
    end

    -- todo - this is replacing ADDON_SYMBOL_TABLE.mt over and over
    setmetatable(tableToPenetrate, { __index = parent }) -- inherit all members of the Global namespace (or parent, if provided)

    -- Step 2 - supplant the callers previous namespace with the designated table
    setfenv(distance or 2, tableToPenetrate) -- the 2 designates the CALLER's env
end

function ADDON_SYMBOL_TABLE.NEW_Wormhole(table, parent)
    if not table then
        table = ADDON_SYMBOL_TABLE
    end
    if not parent then
        if table == ADDON_SYMBOL_TABLE then
            parent = _G
        else
            parent = ADDON_SYMBOL_TABLE -- can I automatically get the parent to "table" ?
        end
    end

    local newMt
    local ogMt = getmetatable(table)
    if ogMt then
        local ogIndex = ogMt.__index
        if ogIndex then
            local newIndex
            if isFunction(ogIndex) then
                newIndex = function(key) return ogIndex(key) or parent[key]   end
            else
                newIndex = function(key) return ogIndex[key] or parent[key]   end
            end
            ogMt.__index = newIndex
            newMt = ogMt
        else
            newIndex = parent
            ogMt.__index = newIndex
            newMt = ogMt
        end
    else
        newMt = { __index = parent }
    end
    setmetatable(table, newMt)
    setfenv(2, table) -- the 2 designates the CALLER's env
end
