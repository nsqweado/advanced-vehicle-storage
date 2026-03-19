return {
  ui = {
    eyebrow = 'Main Garage',
    search_placeholder = 'Search plate or vehicle...',
    no_vehicles = 'No vehicles found',
    no_vehicles_desc = 'There are no registered vehicles for this garage.',
    stats = { fuel = 'Fuel', engine = 'Engine', body = 'Body' },
    state = { stored = 'Stored', out = 'Outside', other_garage = 'Other Garage' },
    notes = {
      can_spawn = 'You can take this vehicle out from this garage.',
      remote_spawn = 'Remote retrieve is enabled. You can spawn this vehicle from your current location.',
      out_world = 'This vehicle is currently outside in the world.'
    },
    actions = {
      take_out = 'Take Out',
      already_out = 'Vehicle Already Outside',
      rename = 'Rename',
      save = 'Save',
      cancel = 'Cancel'
    },
    labels = {
      plate = 'Plate',
      selected_vehicle = 'Selected Vehicle',
      custom_name = 'Custom Name',
      vehicle_name = 'Vehicle Name',
      status = 'Status'
    },
    rename_modal = {
      title = 'Edit Vehicle Name',
      description = 'You can set a custom name for this vehicle. Leave empty to use the default name.',
      placeholder = 'e.g. Boss Ride'
    }
  },
  notify = {
    spawn_blocked = 'The vehicle spawn point is occupied.',
    invalid_model = 'Vehicle model could not be loaded.',
    invalid_coords = 'Vehicle spawn coordinates are invalid.',
    vehicle_failed = 'Vehicle could not be spawned.',
    vehicle_spawned = 'Vehicle taken out: %s',
    must_be_in_vehicle = 'You must be inside the vehicle to store it.',
    must_be_driver = 'You must be in the driver seat to store it.',
    plate_not_found = 'Vehicle plate could not be read.',
    not_yours_db = 'This vehicle is not yours or could not be found in the database.',
    wrong_garage = 'This vehicle is not assigned to this garage.',
    already_out = 'Vehicle is already outside.',
    not_yours = 'This vehicle is not yours.',
    stored_success = '%s has been stored in the garage.',
    rename_saved = 'Vehicle name updated.',
    rename_failed = 'Vehicle name could not be updated.'
  },
  interact = {
    open_garage = '[E] Open %s',
    store_vehicle = '[E] Store Vehicle at %s'
  }
}
