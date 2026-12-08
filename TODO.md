# TODO — Petualangan The Cup Tip (Spin-Off)

Status Versi: `1.0.1` (Build Code `5` — Karakter GLB Asli The Cup Tip + Tema Kerajaan Entah Berantah di Kayangan)

## Phase 1 — Core Mario-Style Spin-Off (Selesai)
- [x] Karakter 3D **asli The Cup Tip** (`res://assets/models/buddy.glb` tanpa modifikasi geometri, animasi `LegL/LegR/ArmL/ArmR` identik `Unit.gd`)
- [x] Fisika 2.5D Platformer ramah & santai: 5 HP, coyote time `0.16s`, jump buffer `0.18s`, double jump, dash, stomp forgiving, sundul peti `?`
- [x] Generator tekstur prosedural **Kerajaan Entah Berantah di Kayangan** (`SkyKingdomTextures.gd`: marmer berurat emas, permadani rumput kayangan, pilar ukiran emas, awan bercahaya, peti harta & jembatan kristal)
- [x] 3 Stage ramah bertema Kayangan: *World 1-1 Taman Awan Kayangan*, *World 1-2 Jembatan Pelangi Senja*, *World 1-3 Istana Mahkota Kayangan* + kastil/gapura latar belakang
- [x] Kontrol layar sentuh **3D Glass Multi-Touch ala The Cup Tip** (`Joystick`, `JUMP`, `SPARK`, `DASH`) + HUD & Stage Clear / Game Over
- [x] Switch `run/main_scene` ke `CupTipAdventure.tscn` + CI/CD Signed Release APK ke Telegram

## Phase 2 — Ekspansi Berikutnya
- [ ] Tambah Boss Stage di akhir World 1-3 (Raja Awan / Penjaga Mahkota Kayangan)
- [ ] Tambah SFX loncat, koin, injak musuh, dan BGM ceria bertema kerajaan kayangan
- [ ] Tambah World Select Menu & pilihan warna tim The Cup Tip (Biru / Merah / Kuning / Hijau)
