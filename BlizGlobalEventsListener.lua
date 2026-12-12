-- BlizGlobalEventsListener.lua
-- register callbacks for global (non-frame) events

-------------------------------------------------------------------------------
-- Module Loading
-------------------------------------------------------------------------------

local ADDON_NAME, ADDON_SYMBOL_TABLE = ...
ADDON_SYMBOL_TABLE.Wormhole()
local zebug = Zebug:new(Zebug.WARN)

---@class BlizGlobalEventsListener
BlizGlobalEventsListener = {}

local counter = {}

-------------------------------------------------------------------------------
-- Event Handler Registration
-------------------------------------------------------------------------------

---@param zelf table will act as the "self" object in all eventHandlers
---@param eventHandlers table<string, function> key -> "EVENT_NAME" , value -> handlerCallback
---@param addonLoadHanders table<string, function> key -> "OtherAddonName" , value -> funcToCallWhenOtherAddonLoads
-- Note: addons that load before yours will not be handled.  Use C_AddOns.IsAddOnLoaded(addonName) instead
function BlizGlobalEventsListener:register(zelf, eventHandlers, addonLoadHanders)
    local handlers = {}

    -------------------------------------------------------------------------------
    -- DISPATCHER START -----------------------------------------------------------
    -- receives the EVENT and invokes the correct func
    local dispatcher = function(listenerFrame, eventName, ...)

        -- keep a counter of how many times the event has happened
        if not counter[eventName] then
            counter[eventName] = 1
        else
            counter[eventName] = counter[eventName] + 1
        end

        local handler = handlers[eventName]
        -- pass along the args provided by the Bliz event as "..."
        handler(zelf, eventName, counter[eventName], ...)
    end
    -- DISPATCHER END --------------------------------------------------------------
    -------------------------------------------------------------------------------

    -- create a frame object that will listen to all events then invoke the dispatcher
    local eventListenerFrame = CreateFrame(FrameType.FRAME, ADDON_NAME.."BlizGlobalEventsListener")
    eventListenerFrame:SetScript(Script.ON_EVENT, dispatcher)


    -------------------------------------------------------------------------------
    -- ADDON_LOADED DISPATCHER START ----------------------------------------------
    -- create a special handler for the ADDON_LOADED event
    -- so each addon will be handled according to its name
    local oldHandler = handlers.ADDON_LOADED -- preserve the existing handler (if any) before we create a new handler
    local dispatcherJustFor_ADDON_LOADED = function(zelf, eventName, count, loadedAddonName)
        --[START CALLBACK]--
        if oldHandler then
            zebug.warn:print("triggering the existing ADDON_LOADED handler", oldHandler)
            oldHandler(zelf)
        end

        if not addonLoadHanders then return eventListenerFrame end

        -- find a handler for the addon that just triggered the ADDON_LOADED event
        for addonName, handler in pairs(addonLoadHanders) do
            zebug.trace:name("dispatcher"):print("loaded",loadedAddonName, "comparing to",addonName, "handler",handler)
            if addonName == loadedAddonName then
                zebug.info:print("invoking", addonName)
                handler(zelf, addonName)
                addonLoadHanders[addonName] = nil
                break
            end
        end
        --[END CALLBACK]--
    end
    -- ADDON_LOADED DISPATCHER END -------------------------------------------------
    -------------------------------------------------------------------------------

    handlers.ADDON_LOADED = dispatcherJustFor_ADDON_LOADED
    
    for eventName, handler in pairs(eventHandlers) do
        zebug.info:print("registering ",eventName)
        local unitTarget
        if isTable(handler) then
            unitTarget = handler.unitTarget
            handler = handler.handler
        end
        handlers[eventName] = handler

        if unitTarget then
            eventListenerFrame:RegisterUnitEvent(eventName, unitTarget) -- TODO - support multiple units
        else
            eventListenerFrame:RegisterEvent(eventName)
        end
    end

    return eventListenerFrame
end
