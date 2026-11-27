--[[ KD-Binoculars · server · usable items for ESX / QBCore / Qbox and the command item check ]]

local function started(res) return GetResourceState(res) == 'started' end

local ESX, QB
local function framework()
    if started('es_extended') and not ESX then
        pcall(function() ESX = exports.es_extended:getSharedObject() end)
    end
    if started('qb-core') and not QB then
        pcall(function() QB = exports['qb-core']:GetCoreObject() end)
    end
end

local function count(src, item)
    if started('ox_inventory') then
        local ok, n = pcall(function() return exports.ox_inventory:Search(src, 'count', item) end)
        return ok and (tonumber(n) or 0) or 0
    end
    framework()
    if ESX then
        local x = ESX.GetPlayerFromId(src)
        local it = x and x.getInventoryItem(item)
        return it and (it.count or it.amount or 0) or 0
    end
    if QB then
        local p = QB.Functions.GetPlayer(src)
        local it = p and p.Functions.GetItemByName(item)
        return it and (it.amount or it.count or 0) or 0
    end
    return 1 -- standalone: nothing to check
end

-- With ox_inventory the item calls the client export directly (see install/ox_inventory.lua).
CreateThread(function()
    Wait(1000)
    if started('ox_inventory') then return end
    framework()
    for name in pairs(Config.Items) do
        if ESX then
            ESX.RegisterUsableItem(name, function(src) TriggerClientEvent('kd_binoculars:use', src, name) end)
        elseif QB then
            QB.Functions.CreateUseableItem(name, function(src) TriggerClientEvent('kd_binoculars:use', src, name) end)
        end
    end
end)

RegisterNetEvent('kd_binoculars:command', function()
    local src = source
    if not Config.Command then return end
    -- use the best pair the player carries
    local best = nil
    for name in pairs(Config.Items) do
        if count(src, name) > 0 and (not best or Config.Items[name].zoom[2] > Config.Items[best].zoom[2]) then best = name end
    end
    if not best then return TriggerClientEvent('kd_binoculars:notify', src, 'no_item') end
    TriggerClientEvent('kd_binoculars:use', src, best)
end)
