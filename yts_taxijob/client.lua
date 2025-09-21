ESX = exports['es_extended']:getSharedObject()

local isOnDuty = false
local jobVehicle = nil
local currentMissionBlip = nil
local missionActive = false
local currentCustomerPed = nil


RegisterNetEvent('taxi:setDuty')
AddEventHandler('taxi:setDuty', function(status)
    isOnDuty = status
    if status then
        local model = GetHashKey(Config.VehicleModel)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Citizen.Wait(0)
        end
        jobVehicle = CreateVehicle(model, Config.VehicleSpawn.x, Config.VehicleSpawn.y, Config.VehicleSpawn.z, Config.VehicleSpawn.w, true, false)
        SetVehicleOnGroundProperly(jobVehicle)
        SetEntityAsMissionEntity(jobVehicle, true, true)
        SetPedIntoVehicle(PlayerPedId(), jobVehicle, -1)
        ESX.ShowNotification('You have been provided with a taxi cab.')

        
        Citizen.CreateThread(function()
            while isOnDuty do
                startMission()
                Citizen.Wait(180000) -- 3 minutes
            end
        end)
    else
        
        missionActive = false
        
        
        if currentMissionBlip and DoesBlipExist(currentMissionBlip) then
            RemoveBlip(currentMissionBlip)
            currentMissionBlip = nil
        end
        
        
        if currentCustomerPed and DoesEntityExist(currentCustomerPed) then
            DeleteEntity(currentCustomerPed)
            currentCustomerPed = nil
        end
        
        
        if DoesEntityExist(jobVehicle) then
            DeleteVehicle(jobVehicle)
            jobVehicle = nil
        end
        
        ESX.ShowNotification('You have clocked off duty. All active missions cancelled.')
    end
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if ESX.PlayerData.job and ESX.PlayerData.job.name == 'taxi' then
            local blip = AddBlipForCoord(Config.ClockLocation)
            SetBlipSprite(blip, Config.BlipSprite)
            SetBlipColour(blip, Config.BlipColor)
            SetBlipAsShortRange(blip, true)
            SetBlipScale(blip, 1.0)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString('Taxi Headquarters')
            EndTextCommandSetBlipName(blip)
            break 
        end
    end
end)


RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    if job.name == 'taxi' then
        Citizen.CreateThread(function()
            local blip = AddBlipForCoord(Config.ClockLocation)
            SetBlipSprite(blip, Config.BlipSprite)
            SetBlipColour(blip, Config.BlipColor)
            SetBlipAsShortRange(blip, true)
            SetBlipScale(blip, 1.0)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString('Taxi Headquarters')
            EndTextCommandSetBlipName(blip)
        end)
    end
end)


exports.ox_target:addSphereZone({
    coords = Config.ClockLocation,
    radius = 1.5,
    debug = false,
    options = {
        {
            name = 'taxi:clock',
            label = 'Clock In/Out',
            icon = 'fa-solid fa-clock',
            canInteract = function()
                return ESX.PlayerData.job and ESX.PlayerData.job.name == 'taxi'
            end,
            onSelect = function()
                TriggerServerEvent('taxi:toggleDuty')
            end
        }
    }
})


function startMission()
    if not isOnDuty then return end

    local pickup = Config.Pickups[math.random(1, #Config.Pickups)]
    ESX.ShowNotification('New customer waiting at the marked location.')

    currentMissionBlip = AddBlipForCoord(pickup.x, pickup.y, pickup.z)
    SetBlipSprite(currentMissionBlip, 280) -- Ped icon
    SetBlipColour(currentMissionBlip, 5)
    SetBlipRoute(currentMissionBlip, true)
    SetBlipRouteColour(currentMissionBlip, 5)

    missionActive = true

    Citizen.CreateThread(function()
        while missionActive and isOnDuty do
            Citizen.Wait(500)
            local playerPos = GetEntityCoords(PlayerPedId())
            if #(playerPos - pickup) < 20.0 then
                local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                if vehicle == 0 or GetEntityModel(vehicle) ~= GetHashKey(Config.VehicleModel) then
                    ESX.ShowNotification('You need to be in a taxi cab to pick up customers.')
                    if DoesBlipExist(currentMissionBlip) then
                        RemoveBlip(currentMissionBlip)
                        currentMissionBlip = nil
                    end
                    missionActive = false
                    return
                end

                
                local seat = -1
                if IsVehicleSeatFree(vehicle, 1) then
                    seat = 1 
                elseif IsVehicleSeatFree(vehicle, 2) then
                    seat = 2 
                end
                if seat == -1 then
                    ESX.ShowNotification('No space in the back seat.')
                    if DoesBlipExist(currentMissionBlip) then
                        RemoveBlip(currentMissionBlip)
                        currentMissionBlip = nil
                    end
                    missionActive = false
                    return
                end

                
                local model = Config.PedModels[math.random(1, #Config.PedModels)]
                local hash = GetHashKey(model)
                RequestModel(hash)
                while not HasModelLoaded(hash) do
                    Citizen.Wait(0)
                end
                currentCustomerPed = CreatePed("PED_TYPE_CIVMALE", hash, pickup.x, pickup.y, pickup.z, math.random(0, 360) + 0.0, true, false)
                SetEntityAsMissionEntity(currentCustomerPed, true, true)
                SetBlockingOfNonTemporaryEvents(currentCustomerPed, true)

                
                TaskEnterVehicle(currentCustomerPed, vehicle, -1, seat, 1.0, 1, 0)

                if DoesBlipExist(currentMissionBlip) then
                    RemoveBlip(currentMissionBlip)
                end

               
                while not IsPedInAnyVehicle(currentCustomerPed, false) and missionActive and isOnDuty do
                    Citizen.Wait(500)
                end

                
                if not missionActive or not isOnDuty then
                    if currentCustomerPed and DoesEntityExist(currentCustomerPed) then
                        DeleteEntity(currentCustomerPed)
                        currentCustomerPed = nil
                    end
                    return
                end

                
                local dropoff = Config.Dropoffs[math.random(1, #Config.Dropoffs)]
                ESX.ShowNotification('Take the customer to the marked location.')

                currentMissionBlip = AddBlipForCoord(dropoff.x, dropoff.y, dropoff.z)
                SetBlipSprite(currentMissionBlip, 1) -- Default marker
                SetBlipColour(currentMissionBlip, 1)
                SetBlipRoute(currentMissionBlip, true)
                SetBlipRouteColour(currentMissionBlip, 1)

                
                while missionActive and isOnDuty do
                    Citizen.Wait(500)
                    playerPos = GetEntityCoords(PlayerPedId())
                    if #(playerPos - dropoff) < 20.0 then
                        
                        TaskLeaveVehicle(currentCustomerPed, vehicle, 0)
                        
                        
                        while IsPedInAnyVehicle(currentCustomerPed, false) and missionActive and isOnDuty do
                            Citizen.Wait(100)
                        end
                        
                        
                        if not missionActive or not isOnDuty then
                            if currentCustomerPed and DoesEntityExist(currentCustomerPed) then
                                DeleteEntity(currentCustomerPed)
                                currentCustomerPed = nil
                            end
                            return
                        end
                        
                        
                        local pedPos = GetEntityCoords(currentCustomerPed)
                        local walkDistance = math.random(15, 30)
                        local walkAngle = math.random(0, 360)
                        local walkX = pedPos.x + math.cos(math.rad(walkAngle)) * walkDistance
                        local walkY = pedPos.y + math.sin(math.rad(walkAngle)) * walkDistance
                        
                        
                        SetBlockingOfNonTemporaryEvents(currentCustomerPed, false) 
                        TaskGoToCoordAnyMeans(currentCustomerPed, walkX, walkY, pedPos.z, 1.0, 0, 0, 786603, 0xbf800000)
                        
                        -- Clean up the ped after they've walked away (15 seconds)
                        local pedToCleanup = currentCustomerPed
                        currentCustomerPed = nil
                        Citizen.CreateThread(function()
                            Citizen.Wait(15000)
                            if DoesEntityExist(pedToCleanup) then
                                DeleteEntity(pedToCleanup)
                            end
                        end)

                        if DoesBlipExist(currentMissionBlip) then
                            RemoveBlip(currentMissionBlip)
                            currentMissionBlip = nil
                        end

                        
                        local tip = math.random(Config.TipMin, Config.TipMax)
                        ESX.ShowNotification('Customer tipped you $' .. tip .. '!') -- UI popup via notification

                        TriggerServerEvent('taxi:completeRide', tip)

                        missionActive = false
                        return
                    end
                end
            end
        end
        
        
        if not isOnDuty then
            if currentMissionBlip and DoesBlipExist(currentMissionBlip) then
                RemoveBlip(currentMissionBlip)
                currentMissionBlip = nil
            end
            if currentCustomerPed and DoesEntityExist(currentCustomerPed) then
                DeleteEntity(currentCustomerPed)
                currentCustomerPed = nil
            end
            missionActive = false
        end
    end)
end