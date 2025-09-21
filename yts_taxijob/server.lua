ESX = exports['es_extended']:getSharedObject()

local onDuty = {}
local completedRides = {}


RegisterServerEvent('taxi:toggleDuty')
AddEventHandler('taxi:toggleDuty', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.job.name ~= 'taxi' then
        return
    end

    if onDuty[source] then
        
        local pay = (completedRides[source] or 0) * Config.RidePay
        exports.ox_inventory:AddItem(source, 'money', pay)
        xPlayer.showNotification('You clocked off and received $' .. pay .. ' for your rides.')
        onDuty[source] = false
        completedRides[source] = 0
        TriggerClientEvent('taxi:setDuty', source, false)
    else
        
        onDuty[source] = true
        completedRides[source] = 0
        xPlayer.showNotification('You clocked on as a taxi driver.')
        TriggerClientEvent('taxi:setDuty', source, true)
    end
end)


RegisterServerEvent('taxi:completeRide')
AddEventHandler('taxi:completeRide', function(tip)
    local source = source
    if not onDuty[source] then return end

    exports.ox_inventory:AddItem(source, 'money', tip)
    completedRides[source] = (completedRides[source] or 0) + 1
end)


AddEventHandler('playerDropped', function(reason)
    local source = source
    onDuty[source] = nil
    completedRides[source] = nil
end)