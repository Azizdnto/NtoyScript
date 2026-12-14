# NtoyScript

Script Luau untuk Roblox (*Drag Drive Simulator*) yang dirancang agar kompatibel dengan berbagai executor (termasuk Madium).

## Struktur File
- `main.lua` — Script utama (UI + fitur).
- `tools/inspect_drag_drive.lua` — Script bantu untuk mengecek nama `RemoteEvent` dan tombol `PlayerGui` di dalam game *Drag Drive Simulator*.

## Cara Pakai via GitHub Loader
1. Buat repository baru di GitHub dengan nama **`NtoyScript`** (Public).
2. Upload/push `main.lua` ke branch `main`.
3. Jalankan di executor dengan loader:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/<USERNAME_GITHUB>/NtoyScript/refs/heads/main/main.lua"))()
```
*(Ganti `<USERNAME_GITHUB>` dengan username GitHub kamu).*
