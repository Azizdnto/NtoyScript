# NtoyScript

Script Luau untuk Roblox (*Drag Drive Simulator*) yang dirancang agar kompatibel dengan berbagai executor (termasuk Madium).

## Struktur File
- `main.lua` — Universal Loader (mendeteksi game lewat `PlaceId` / nama game, hanya jalan jika game terdaftar).
- `games/drag_drive.lua` — Script Control Center UI & Auto Spawn Motor untuk *Drag Drive Simulator*.
- `tools/inspect_drag_drive.lua` — Script bantu untuk mengecek nama `RemoteEvent` dan tombol `PlayerGui`.
- `tools/spy_spawn.lua` — Script bantu untuk melihat argumen `SpawnCar:FireServer(...)`.

## Cara Pakai via GitHub Loader
1. Buat repository baru di GitHub dengan nama **`NtoyScript`** (Public).
2. Upload/push `main.lua` ke branch `main`.
3. Jalankan di executor dengan loader:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Azizdnto/NtoyScript/refs/heads/main/main.lua"))()
```
