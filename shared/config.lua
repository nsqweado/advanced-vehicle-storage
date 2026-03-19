Config = {}

Config.Debug = false
Config.Locale = 'tr'

Config.InteractDistance = 2.2
Config.StoreDistance = 4.0
Config.SpawnInsideVehicle = true
Config.DefaultFuel = 100.0
Config.ShowAllOwnedVehicles = true

Config.UseKeysScript = true
Config.KeysEvent = 'vehiclekeys:client:SetOwner'
Config.FuelScript = 'LegacyFuel'

Config.Marker = {
    enabled = true,
    type = 2,
    scale = vec3(0.28, 0.28, 0.18),
    color = { r = 66, g = 170, b = 255, a = 160 },
    rotate = true,
    bobUpAndDown = false
}

Config.StoreMarker = {
    enabled = true,
    type = 36,
    scale = vec3(0.55, 0.55, 0.45),
    color = { r = 80, g = 220, b = 170, a = 140 },
    rotate = false,
    bobUpAndDown = false
}

Config.VehicleImageSource = 'remote'
Config.VehicleImageBasePath = 'img/vehicles/'
Config.VehicleImageRemoteBaseUrl = 'https://docs.fivem.net/vehicles/'
Config.VehicleImageExtension = 'webp'

Config.VehicleTable = 'player_vehicles'
Config.OwnerColumn = 'citizenid'
Config.VehicleColumn = 'vehicle'
Config.HashColumn = 'hash'
Config.PlateColumn = 'plate'
Config.GarageColumn = 'garage'
Config.FuelColumn = 'fuel'
Config.EngineColumn = 'engine'
Config.BodyColumn = 'body'
Config.StateColumn = 'state'
Config.ModsColumn = 'mods'
Config.IdColumn = 'id'
Config.TrimPlateSpaces = true
Config.TreatNilStateAsStored = true

Config.StateStored = 1
Config.StateOut = 0

Config.CustomNameTable = 'nsq_garage_vehicle_names'

Config.Garages = {
    motel = {
        label = 'Motel Garajı',
        ped = {
            model = 's_m_m_autoshop_02',
            coords = vec4(273.43, -343.99, 44.92, 161.24),
            scenario = 'WORLD_HUMAN_CLIPBOARD'
        },
        openPoint = vec3(273.43, -343.99, 44.92),
        vehicleSpawn = vec4(274.87, -330.25, 44.92, 160.0),
        storePoint = vec3(281.74, -339.62, 44.92),
        storeRadius = 5.0,
        blip = {
            enabled = true,
            sprite = 357,
            color = 3,
            scale = 0.7
        }
    },
        hastane = {
        label = 'Hastane Garajı',
        ped = {
            model = 's_m_m_autoshop_02',
            coords = vec4(298.99, -616.55, 43.45, 70.74),
            scenario = 'WORLD_HUMAN_CLIPBOARD'
        },
        openPoint = vec3(298.99, -616.55, 43.45),
        vehicleSpawn = vec4(288.72, -613.09, 43.41, 71.49),
        storePoint = vec3(294.94, -610.98, 43.36),
        storeRadius = 5.0,
        blip = {
            enabled = true,
            sprite = 357,
            color = 3,
            scale = 0.7
        }
    },

    airport = {
        label = 'Havaalanı Garajı',
        ped = {
            model = 's_m_m_autoshop_02',
            coords = vec4(-796.44, -2024.64, 8.88, 48.55),
            scenario = 'WORLD_HUMAN_CLIPBOARD'
        },
        openPoint = vec3(-796.44, -2024.64, 8.88),
        vehicleSpawn = vec4(-800.12, -2016.30, 8.88, 47.0),
        storePoint = vec3(-804.31, -2023.11, 8.88),
        storeRadius = 6.0,
        blip = {
            enabled = true,
            sprite = 357,
            color = 3,
            scale = 0.7
        }
    },

    sandy = {
        label = 'Sandy Garajı',
        ped = {
            model = 's_m_m_autoshop_02',
            coords = vec4(1737.89, 3710.79, 34.14, 20.0),
            scenario = 'WORLD_HUMAN_CLIPBOARD'
        },
        openPoint = vec3(1737.89, 3710.79, 34.14),
        vehicleSpawn = vec4(1732.22, 3714.42, 34.15, 20.0),
        storePoint = vec3(1728.34, 3717.91, 34.12),
        storeRadius = 6.0,
        blip = {
            enabled = true,
            sprite = 357,
            color = 3,
            scale = 0.7
        }
    },

    paleto = {
        label = 'Paleto Garajı',
        ped = {
            model = 's_m_m_autoshop_02',
            coords = vec4(105.44, 6613.73, 31.79, 224.0),
            scenario = 'WORLD_HUMAN_CLIPBOARD'
        },
        openPoint = vec3(105.44, 6613.73, 31.79),
        vehicleSpawn = vec4(128.69, 6622.52, 31.78, 315.0),
        storePoint = vec3(126.14, 6618.52, 31.79),
        storeRadius = 6.0,
        blip = {
            enabled = true,
            sprite = 357,
            color = 3,
            scale = 0.7
        }
    }
}
