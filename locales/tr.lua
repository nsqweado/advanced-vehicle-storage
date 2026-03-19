return {
  ui = {
    eyebrow = 'Ana Garaj',
    search_placeholder = 'Plaka veya araç adı ara...',
    no_vehicles = 'Araç bulunamadı',
    no_vehicles_desc = 'Bu garaj için kayıtlı araç görünmüyor.',
    stats = { fuel = 'Yakıt', engine = 'Motor', body = 'Kaporta' },
    state = { stored = 'Garajda', out = 'Dışarıda', other_garage = 'Diğer Garaj' },
    notes = {
      can_spawn = 'Aracı bu garajdan çıkarabilirsin.',
      remote_spawn = 'Uzaktan çekme açık. Bu aracı bulunduğun yerden çıkarabilirsin.',
      out_world = 'Araç şu an dünyada dışarıda görünüyor.'
    },
    actions = {
      take_out = 'Aracı Çıkar',
      already_out = 'Araç Zaten Dışarıda',
      rename = 'İsmi Değiştir',
      save = 'Kaydet',
      cancel = 'İptal'
    },
    labels = {
      plate = 'Plaka',
      selected_vehicle = 'Seçili Araç',
      custom_name = 'Özel İsim',
      vehicle_name = 'Araç Adı',
      status = 'Durum'
    },
    rename_modal = {
      title = 'Araç İsmini Düzenle',
      description = 'Bu araca özel bir isim verebilirsin. Boş bırakırsan varsayılan isim kullanılır.',
      placeholder = 'Örn: Patron Arabası'
    }
  },
  notify = {
    spawn_blocked = 'Araç çıkarma noktası dolu.',
    invalid_model = 'Araç modeli yüklenemedi.',
    invalid_coords = 'Spawn koordinatları geçersiz.',
    vehicle_failed = 'Araç çıkarılamadı.',
    vehicle_spawned = 'Araç çıkarıldı: %s',
    must_be_in_vehicle = 'Aracı garaja koymak için araç içinde olmalısın.',
    must_be_driver = 'Aracı garaja koymak için sürücü koltuğunda olmalısın.',
    plate_not_found = 'Araç plakası okunamadı.',
    not_yours_db = 'Bu araç sana ait değil veya veritabanında bulunamadı.',
    wrong_garage = 'Bu araç bu garajda değil.',
    already_out = 'Araç zaten dışarıda.',
    not_yours = 'Bu araç sana ait değil.',
    stored_success = '%s garaja koyuldu.',
    rename_saved = 'Araç ismi güncellendi.',
    rename_failed = 'Araç ismi güncellenemedi.'
  },
  interact = {
    open_garage = '[E] %s Aç',
    store_vehicle = '[E] %s Aracı Koy'
  }
}
