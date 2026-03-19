local QBCore = exports['qb-core']:GetCoreObject()

local function debugPrint(...)
    if Config.Debug then print('[nsq_garage]', ...) end
end

local function decodeMods(value)
    if not value or value == '' then return {} end
    if type(value) == 'table' then return value end
    local ok, decoded = pcall(json.decode, value)
    if ok and type(decoded) == 'table' then return decoded end
    return {}
end

local function normalizePlate(plate)
    plate = tostring(plate or '')
    if Config.TrimPlateSpaces then plate = plate:gsub('%s+', '') end
    return plate:upper()
end

local function getOwnerValue(Player)
    if not Player then return nil end
    if Config.OwnerColumn == 'license' then return Player.PlayerData.license end
    return Player.PlayerData.citizenid
end

local function getQueryColumns()
    return ([[%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s]]):format(
        Config.IdColumn,
        Config.OwnerColumn,
        Config.VehicleColumn,
        Config.HashColumn,
        Config.PlateColumn,
        Config.GarageColumn,
        Config.FuelColumn,
        Config.EngineColumn,
        Config.BodyColumn,
        Config.StateColumn,
        Config.ModsColumn
    )
end

local function mapVehicleRow(row)
    return {
        id = row[Config.IdColumn],
        citizenid = row[Config.OwnerColumn],
        vehicle = row[Config.VehicleColumn],
        hash = row[Config.HashColumn],
        plate = row[Config.PlateColumn],
        garage = row[Config.GarageColumn],
        fuel = row[Config.FuelColumn],
        engine = row[Config.EngineColumn],
        body = row[Config.BodyColumn],
        state = row[Config.StateColumn],
        mods = decodeMods(row[Config.ModsColumn]),
        customName = row.customName
    }
end

local function ensureCustomNameTable()
    local query = ([[
        CREATE TABLE IF NOT EXISTS %s (
            id INT NOT NULL AUTO_INCREMENT,
            owner VARCHAR(64) NOT NULL,
            plate VARCHAR(32) NOT NULL,
            custom_name VARCHAR(100) NULL,
            created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            UNIQUE KEY owner_plate_unique (owner, plate)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]):format(Config.CustomNameTable)
    MySQL.query.await(query)
end

CreateThread(ensureCustomNameTable)

local function getCustomNames(ownerValue)
    local rows = MySQL.query.await(([[SELECT plate, custom_name FROM %s WHERE owner = ?]]):format(Config.CustomNameTable), { ownerValue }) or {}
    local map = {}
    for i = 1, #rows do
        map[normalizePlate(rows[i].plate)] = rows[i].custom_name
    end
    return map
end

local function getVehicles(ownerValue, garageId)
    local query, params
    local columns = getQueryColumns()

    if Config.ShowAllOwnedVehicles then
        query = ([[SELECT %s FROM %s WHERE %s = ? ORDER BY %s ASC]]):format(columns, Config.VehicleTable, Config.OwnerColumn, Config.VehicleColumn)
        params = { ownerValue }
    else
        query = ([[SELECT %s FROM %s WHERE %s = ? AND %s = ? ORDER BY %s ASC]]):format(columns, Config.VehicleTable, Config.OwnerColumn, Config.GarageColumn, Config.VehicleColumn)
        params = { ownerValue, garageId }
    end

    local result = MySQL.query.await(query, params) or {}
    local customNames = getCustomNames(ownerValue)
    local mapped = {}

    for i = 1, #result do
        local row = result[i]
        row.customName = customNames[normalizePlate(row[Config.PlateColumn])]
        mapped[i] = mapVehicleRow(row)
    end

    return mapped
end

local function getVehicleByPlate(ownerValue, plate)
    local columns = getQueryColumns()
    local query = ([[SELECT %s FROM %s WHERE %s = ? LIMIT 100]]):format(columns, Config.VehicleTable, Config.OwnerColumn)
    local rows = MySQL.query.await(query, { ownerValue }) or {}
    local wanted = normalizePlate(plate)

    for i = 1, #rows do
        if normalizePlate(rows[i][Config.PlateColumn]) == wanted then
            return mapVehicleRow(rows[i])
        end
    end

    return nil
end

QBCore.Functions.CreateCallback('nsq_garage:server:getVehicles', function(source, cb, garageId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return cb({}) end

    local ownerValue = getOwnerValue(Player)
    if not ownerValue then return cb({}) end
    cb(getVehicles(ownerValue, garageId))
end)

QBCore.Functions.CreateCallback('nsq_garage:server:saveVehicleName', function(source, cb, plate, customName)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not plate then return cb(false) end

    local ownerValue = getOwnerValue(Player)
    local vehicleData = getVehicleByPlate(ownerValue, plate)
    if not vehicleData then return cb(false) end

    customName = tostring(customName or ''):sub(1, 100)
    if customName == '' then
        MySQL.query.await(([[DELETE FROM %s WHERE owner = ? AND plate = ?]]):format(Config.CustomNameTable), { ownerValue, vehicleData.plate })
        return cb(true)
    end

    MySQL.insert.await(([[
        INSERT INTO %s (owner, plate, custom_name)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE custom_name = VALUES(custom_name)
    ]]):format(Config.CustomNameTable), { ownerValue, vehicleData.plate, customName })

    cb(true)
end)

RegisterNetEvent('nsq_garage:server:spawnVehicle', function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or type(data) ~= 'table' then return end

    local garageId = data.garageId
    local plate = data.plate
    local spawnCoords = data.spawnCoords
    local garage = Config.Garages[garageId]
    if not garage or not plate or not spawnCoords then return end

    local ownerValue = getOwnerValue(Player)
    local vehicleData = getVehicleByPlate(ownerValue, plate)
    if not vehicleData then
        TriggerClientEvent('QBCore:Notify', src, Lang('notify.not_yours_db'), 'error')
        return
    end

    if not Config.ShowAllOwnedVehicles and vehicleData.garage ~= garageId then
        TriggerClientEvent('QBCore:Notify', src, Lang('notify.wrong_garage'), 'error')
        return
    end

    local state = tonumber(vehicleData.state)
    if state == nil and Config.TreatNilStateAsStored then state = Config.StateStored end
    if state ~= Config.StateStored then
        TriggerClientEvent('QBCore:Notify', src, Lang('notify.already_out'), 'error')
        return
    end

    local model = vehicleData.hash and tonumber(vehicleData.hash) or joaat(vehicleData.vehicle)

    MySQL.update.await(([[UPDATE %s SET %s = ? WHERE %s = ? AND %s = ?]]):format(
        Config.VehicleTable, Config.StateColumn, Config.OwnerColumn, Config.PlateColumn
    ), { Config.StateOut, ownerValue, vehicleData.plate })

    TriggerClientEvent('nsq_garage:client:doSpawnVehicle', src, {
        model = model,
        plate = vehicleData.plate,
        props = vehicleData.mods or {},
        fuel = tonumber(vehicleData.fuel) or Config.DefaultFuel,
        engine = tonumber(vehicleData.engine) or 1000.0,
        body = tonumber(vehicleData.body) or 1000.0,
        garageId = garageId,
        spawnCoords = spawnCoords
    })
end)

RegisterNetEvent('nsq_garage:server:updateOutsideState', function(plate, garageId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or not plate or not garageId or not Config.Garages[garageId] then return end

    local ownerValue = getOwnerValue(Player)
    MySQL.update.await(([[UPDATE %s SET %s = ?, %s = ? WHERE %s = ? AND %s = ?]]):format(
        Config.VehicleTable, Config.StateColumn, Config.GarageColumn, Config.OwnerColumn, Config.PlateColumn
    ), { Config.StateOut, garageId, ownerValue, plate })
end)

RegisterNetEvent('nsq_garage:server:storeVehicle', function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or type(data) ~= 'table' then return end

    local plate = data.plate
    local garageId = data.garageId
    local props = data.props or {}
    local fuel = tonumber(data.fuel) or Config.DefaultFuel
    local engine = tonumber(data.engine) or 1000.0
    local body = tonumber(data.body) or 1000.0
    if not plate or not garageId or not Config.Garages[garageId] then return end

    local ownerValue = getOwnerValue(Player)
    local vehicleData = getVehicleByPlate(ownerValue, plate)
    if not vehicleData then
        TriggerClientEvent('QBCore:Notify', src, Lang('notify.not_yours'), 'error')
        return
    end

    MySQL.update.await(([[UPDATE %s SET %s = ?, %s = ?, %s = ?, %s = ?, %s = ?, %s = ? WHERE %s = ? AND %s = ?]]):format(
        Config.VehicleTable, Config.ModsColumn, Config.FuelColumn, Config.EngineColumn, Config.BodyColumn, Config.StateColumn, Config.GarageColumn, Config.OwnerColumn, Config.PlateColumn
    ), { json.encode(props), fuel, engine, body, Config.StateStored, garageId, ownerValue, vehicleData.plate })

    TriggerClientEvent('QBCore:Notify', src, Lang('notify.stored_success', vehicleData.plate), 'success')
end)

RegisterNetEvent('nsq_garage:server:setStoredOnResourceStop', function(_, plate, garageId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or not plate or not garageId then return end

    local ownerValue = getOwnerValue(Player)
    MySQL.update.await(([[UPDATE %s SET %s = ?, %s = ? WHERE %s = ? AND %s = ?]]):format(
        Config.VehicleTable, Config.StateColumn, Config.GarageColumn, Config.OwnerColumn, Config.PlateColumn
    ), { Config.StateStored, garageId, ownerValue, plate })
end)
