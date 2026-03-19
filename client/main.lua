local QBCore = exports['qb-core']:GetCoreObject()
local spawnedPeds = {}
local nuiOpen = false
local currentGarageId = nil

local function debugPrint(...)
    if Config.Debug then
        print('[nsq_garage]', ...)
    end
end

local function loadModel(model)
    local modelHash = type(model) == 'number' and model or joaat(model)
    if not IsModelInCdimage(modelHash) then return false end
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(0) end
    return modelHash
end

local function makeBlip(garage)
    if not garage.blip or not garage.blip.enabled then return end
    local blip = AddBlipForCoord(garage.ped.coords.x, garage.ped.coords.y, garage.ped.coords.z)
    SetBlipSprite(blip, garage.blip.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, garage.blip.scale)
    SetBlipColour(blip, garage.blip.color)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(garage.label)
    EndTextCommandSetBlipName(blip)
end

local function drawText3D(coords, text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    SetTextScale(0.32, 0.32)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function safeFuelExport(resource, fnName, vehicle, value)
    if GetResourceState(resource) ~= 'started' then return nil end

    local ok, result
    if value ~= nil then
        ok, result = pcall(function()
            return exports[resource][fnName](exports[resource], vehicle, value)
        end)
        if not ok then
            ok, result = pcall(function()
                return exports[resource]:SetFuel(vehicle, value)
            end)
        end
    else
        ok, result = pcall(function()
            return exports[resource][fnName](exports[resource], vehicle)
        end)
        if not ok then
            ok, result = pcall(function()
                return exports[resource]:GetFuel(vehicle)
            end)
        end
    end

    if ok then return result end
    return nil
end

local function setFuel(vehicle, fuel)
    fuel = tonumber(fuel) or Config.DefaultFuel

    if Config.FuelScript == 'LegacyFuel' then
        if safeFuelExport('LegacyFuel', 'SetFuel', vehicle, fuel) ~= nil then return end
    elseif Config.FuelScript == 'ps-fuel' then
        if safeFuelExport('ps-fuel', 'SetFuel', vehicle, fuel) ~= nil then return end
    elseif Config.FuelScript == 'cdn-fuel' then
        if safeFuelExport('cdn-fuel', 'SetFuel', vehicle, fuel) ~= nil then return end
    end

    SetVehicleFuelLevel(vehicle, fuel + 0.0)
    Entity(vehicle).state.fuel = fuel
end

local function getFuel(vehicle)
    if Config.FuelScript == 'LegacyFuel' then
        local fuel = safeFuelExport('LegacyFuel', 'GetFuel', vehicle)
        if fuel ~= nil then return tonumber(fuel) or Config.DefaultFuel end
    elseif Config.FuelScript == 'ps-fuel' then
        local fuel = safeFuelExport('ps-fuel', 'GetFuel', vehicle)
        if fuel ~= nil then return tonumber(fuel) or Config.DefaultFuel end
    elseif Config.FuelScript == 'cdn-fuel' then
        local fuel = safeFuelExport('cdn-fuel', 'GetFuel', vehicle)
        if fuel ~= nil then return tonumber(fuel) or Config.DefaultFuel end
    end

    local stateFuel = Entity(vehicle).state.fuel
    if stateFuel ~= nil then return tonumber(stateFuel) or Config.DefaultFuel end
    return tonumber(GetVehicleFuelLevel(vehicle)) or Config.DefaultFuel
end

local function isSpawnPointClear(coords)
    return not IsAnyVehicleNearPoint(coords.x, coords.y, coords.z, 3.0)
end

local function getVehicleDisplayName(vehicleModel)
    local modelHash = type(vehicleModel) == 'number' and vehicleModel or joaat(vehicleModel)
    local display = GetDisplayNameFromVehicleModel(modelHash)
    local label = GetLabelText(display)
    if label == 'NULL' or not label or label == '' then
        return tostring(vehicleModel)
    end
    return label
end

local function getVehicleImage(modelName)
    modelName = tostring(modelName or 'unknown'):lower()
    if Config.VehicleImageSource == 'remote' and Config.VehicleImageRemoteBaseUrl ~= '' then
        return ('%s%s.%s'):format(Config.VehicleImageRemoteBaseUrl, modelName, Config.VehicleImageExtension)
    end
    return ('%s%s.%s'):format(Config.VehicleImageBasePath, modelName, Config.VehicleImageExtension)
end

local function closeGaragePanel()
    nuiOpen = false
    currentGarageId = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

local function openGaragePanel(garageId)
    local garage = Config.Garages[garageId]
    if not garage then return end

    QBCore.Functions.TriggerCallback('nsq_garage:server:getVehicles', function(vehicles)
        local formatted = {}

        for _, v in ipairs(vehicles or {}) do
            local stateValue = tonumber(v.state)
            if stateValue == nil and Config.TreatNilStateAsStored then stateValue = Config.StateStored end

            local isStored = stateValue == Config.StateStored
            local canSpawn = isStored
            local stateText = isStored and Lang('ui.state.stored') or Lang('ui.state.out')
            local noteText = isStored and Lang('ui.notes.can_spawn') or Lang('ui.notes.out_world')

            if isStored and v.garage and v.garage ~= garageId then
                stateText = ('%s: %s'):format(Lang('ui.state.other_garage'), v.garage)
                noteText = Lang('ui.notes.remote_spawn')
            end

            local modelName = tostring(v.vehicle or v.hash or 'unknown'):lower()
            formatted[#formatted + 1] = {
                plate = v.plate,
                model = modelName,
                name = getVehicleDisplayName(v.hash or v.vehicle),
                customName = v.customName,
                state = stateText,
                garageNote = noteText,
                fuel = math.floor(tonumber(v.fuel) or Config.DefaultFuel),
                engine = math.floor((tonumber(v.engine) or 1000) / 10),
                body = math.floor((tonumber(v.body) or 1000) / 10),
                canSpawn = canSpawn,
                image = getVehicleImage(modelName)
            }
        end

        nuiOpen = true
        currentGarageId = garageId
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'open',
            garageId = garageId,
            garageLabel = garage.label,
            locale = GetLocaleTable(),
            vehicles = formatted
        })
    end, garageId)
end

RegisterNUICallback('close', function(_, cb)
    closeGaragePanel()
    cb('ok')
end)

RegisterNUICallback('spawnVehicle', function(data, cb)
    cb('ok')

    if not data or not data.plate or not currentGarageId then return end
    local garageId = currentGarageId
    local garage = Config.Garages[garageId]
    if not garage then return end

    if not isSpawnPointClear(garage.vehicleSpawn) then
        QBCore.Functions.Notify(Lang('notify.spawn_blocked'), 'error')
        return
    end

    closeGaragePanel()
    TriggerServerEvent('nsq_garage:server:spawnVehicle', {
        garageId = garageId,
        plate = data.plate,
        spawnCoords = garage.vehicleSpawn
    })
end)

RegisterNUICallback('saveVehicleName', function(data, cb)
    if not data or not data.plate then
        cb({ ok = false })
        return
    end

    QBCore.Functions.TriggerCallback('nsq_garage:server:saveVehicleName', function(success)
        if success then
            QBCore.Functions.Notify(Lang('notify.rename_saved'), 'success')
        else
            QBCore.Functions.Notify(Lang('notify.rename_failed'), 'error')
        end
        cb({ ok = success })
    end, data.plate, tostring(data.name or ''))
end)

RegisterNetEvent('nsq_garage:client:doSpawnVehicle', function(data)
    local model = loadModel(data.model)
    if not model then
        QBCore.Functions.Notify(Lang('notify.invalid_model'), 'error')
        return
    end

    local coords = data.spawnCoords
    local x = coords.x or coords[1]
    local y = coords.y or coords[2]
    local z = coords.z or coords[3]
    local heading = coords.w or coords.heading or coords[4] or 0.0

    if not x or not y or not z then
        QBCore.Functions.Notify(Lang('notify.invalid_coords'), 'error')
        SetModelAsNoLongerNeeded(model)
        return
    end

    local vehicle = CreateVehicle(model, x + 0.0, y + 0.0, z + 0.0, heading + 0.0, true, false)
    if not vehicle or vehicle == 0 then
        QBCore.Functions.Notify(Lang('notify.vehicle_failed'), 'error')
        TriggerServerEvent('nsq_garage:server:setStoredOnResourceStop', nil, data.plate, data.garageId)
        SetModelAsNoLongerNeeded(model)
        return
    end

    while not DoesEntityExist(vehicle) do Wait(0) end

    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehRadioStation(vehicle, 'OFF')
    SetVehicleHasBeenOwnedByPlayer(vehicle, true)
    SetVehicleNeedsToBeHotwired(vehicle, false)
    SetVehicleOnGroundProperly(vehicle)
    SetEntityHeading(vehicle, heading + 0.0)
    SetVehicleNumberPlateText(vehicle, data.plate)

    if data.props and next(data.props) then
        QBCore.Functions.SetVehicleProperties(vehicle, data.props)
        Wait(50)
        SetVehicleNumberPlateText(vehicle, data.plate)
    end

    SetVehicleEngineHealth(vehicle, (tonumber(data.engine) or 1000) + 0.0)
    SetVehicleBodyHealth(vehicle, (tonumber(data.body) or 1000) + 0.0)
    setFuel(vehicle, (tonumber(data.fuel) or Config.DefaultFuel) + 0.0)

    local plate = QBCore.Functions.GetPlate(vehicle)
    TriggerServerEvent('nsq_garage:server:updateOutsideState', plate, data.garageId)

    if Config.UseKeysScript and Config.KeysEvent then
        TriggerEvent(Config.KeysEvent, plate)
    end

    if Config.SpawnInsideVehicle then
        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        Wait(200)
        if Config.UseKeysScript and Config.KeysEvent then
            TriggerEvent(Config.KeysEvent, plate)
        end
    end

    SetVehicleEngineOn(vehicle, true, true, false)
    SetModelAsNoLongerNeeded(model)
    QBCore.Functions.Notify(Lang('notify.vehicle_spawned', data.plate), 'success')
end)

local function storeNearestVehicle(garageId)
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        QBCore.Functions.Notify(Lang('notify.must_be_in_vehicle'), 'error')
        return
    end

    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= ped then
        QBCore.Functions.Notify(Lang('notify.must_be_driver'), 'error')
        return
    end

    local plate = QBCore.Functions.GetPlate(vehicle)
    if not plate or plate == '' then
        QBCore.Functions.Notify(Lang('notify.plate_not_found'), 'error')
        return
    end

    local props = QBCore.Functions.GetVehicleProperties(vehicle)
    local fuel = getFuel(vehicle)
    local engine = GetVehicleEngineHealth(vehicle)
    local body = GetVehicleBodyHealth(vehicle)

    TriggerServerEvent('nsq_garage:server:storeVehicle', {
        plate = plate,
        garageId = garageId,
        props = props,
        fuel = fuel,
        engine = engine,
        body = body
    })

    TaskLeaveVehicle(ped, vehicle, 16)
    Wait(1200)
    NetworkFadeOutEntity(vehicle, true, false)
    Wait(350)
    DeleteVehicle(vehicle)
end

local function drawMarkerAt(point, markerCfg)
    if not markerCfg or not markerCfg.enabled then return end
    DrawMarker(
        markerCfg.type or 2,
        point.x, point.y, point.z + 0.12,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        markerCfg.scale and markerCfg.scale.x or 0.32,
        markerCfg.scale and markerCfg.scale.y or 0.32,
        markerCfg.scale and markerCfg.scale.z or 0.20,
        markerCfg.color and markerCfg.color.r or 70,
        markerCfg.color and markerCfg.color.g or 150,
        markerCfg.color and markerCfg.color.b or 255,
        markerCfg.color and markerCfg.color.a or 170,
        markerCfg.bobUpAndDown == true,
        false,
        2,
        markerCfg.rotate == true,
        nil, nil, false
    )
end

CreateThread(function()
    for _, garage in pairs(Config.Garages) do
        local model = loadModel(garage.ped.model)
        if model then
            local ped = CreatePed(0, model, garage.ped.coords.x, garage.ped.coords.y, garage.ped.coords.z - 1.0, garage.ped.coords.w, false, false)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            if garage.ped.scenario then TaskStartScenarioInPlace(ped, garage.ped.scenario, 0, true) end
            spawnedPeds[#spawnedPeds + 1] = ped
            makeBlip(garage)
            SetModelAsNoLongerNeeded(model)
        else
            debugPrint('Ped modeli yüklenemedi:', garage.ped.model)
        end
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local inVehicle = IsPedInAnyVehicle(playerPed, false)
        local shown = false

        for garageId, garage in pairs(Config.Garages) do
            local openPoint = garage.openPoint or vec3(garage.ped.coords.x, garage.ped.coords.y, garage.ped.coords.z)
            local openDist = #(playerCoords - openPoint)
            local storeDist = #(playerCoords - garage.storePoint)

            if openDist < 15.0 then
                sleep = 0
                drawMarkerAt(openPoint, Config.Marker)
                if openDist <= Config.InteractDistance and not nuiOpen and not inVehicle then
                    shown = true
                    drawText3D(openPoint + vec3(0.0, 0.0, 1.0), Lang('interact.open_garage', garage.label))
                    if IsControlJustReleased(0, 38) then
                        openGaragePanel(garageId)
                        Wait(250)
                    end
                end
            end

            if storeDist < ((garage.storeRadius or 5.0) + 10.0) then
                sleep = 0
                drawMarkerAt(garage.storePoint, Config.StoreMarker)
                if storeDist <= Config.StoreDistance and inVehicle and GetPedInVehicleSeat(GetVehiclePedIsIn(playerPed, false), -1) == playerPed then
                    shown = true
                    drawText3D(garage.storePoint + vec3(0.0, 0.0, 1.0), Lang('interact.store_vehicle', garage.label))
                    if IsControlJustReleased(0, 38) then
                        storeNearestVehicle(garageId)
                        Wait(250)
                    end
                end
            end
        end

        Wait(shown and 0 or sleep)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    closeGaragePanel()
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
end)
