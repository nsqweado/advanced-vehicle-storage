# nsq_garage

QBCore için NUI panelli garage scripti.

## Özellikler
- Pedli garage görünümü
- Garage açma noktası `E` tuşu ile çalışır
- Araç koyma noktası `E` tuşu ile çalışır
- Araç çıkarınca oyuncu sürücü koltuğunda spawn olur
- Başka garage kaydındaki araçları da mevcut garage'dan çekebilirsin
- Araçlar SQL'den `player_vehicles` tablosundan gelir
- Araç görselleri FiveM docs üzerinden çekilir

## Gereksinimler
- qb-core
- oxmysql
- ox_lib

## Kurulum
1. Script klasörünü `aligaraj` veya istediğin isimle resources içine at.
2. `ensure scriptadi` ekle.
3. Config içinden garage koordinatlarını düzenle.
4. Database tablo kolonların farklıysa configden kolon adlarını değiştir.

## Noktalar
- `openPoint` = garage panelini açma noktası
- `vehicleSpawn` = aracın spawn olacağı yer
- `storePoint` = aracı geri koyma noktası
