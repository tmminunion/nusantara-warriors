# PLAN — Petualangan The Cup Tip (Spin-Off 2.5D Platformer)

## 1. Ringkasan Proyek
- **Judul**: Petualangan The Cup Tip (Spin-Off semesta *The Cup Tip*)
- **Tema Dunia**: Kerajaan Entah Berantah di Kayangan (*Floating Sky Kingdom*)
- **Genre**: 2.5D Side-Scrolling Platformer ala Super Mario
- **Engine**: Godot 4.5 (`GL Compatibility`, 60 FPS Android)
- **Main Scene**: `res://scenes/adventure/CupTipAdventure.tscn`

## 2. Arsitektur Scene Utama (`CupTipAdventure.tscn`)
```
CupTipAdventure (Node3D + AdventureGameManager.gd)
├── LevelBuilder (Node3D + AdventureLevelBuilder.gd — 3 Stage Kerajaan Kayangan)
├── CupTipPlayer (CharacterBody3D + CupTipPlayer.gd — Model asli assets/models/buddy.glb)
├── AdventureCamera (Node3D + AdventureCamera.gd — Side-scroll + look-ahead + shake)
│   └── Camera3D
├── AdventureHUD (CanvasLayer + AdventureHUD.gd — HP ♥, Shield, Koin, Skor, Timer, Overlay)
└── AdventureControls (CanvasLayer + AdventureControls.gd — 3D Glass Multi-Touch ala The Cup Tip)
```

## 3. Gameplay, Model & Tekstur (`scripts/adventure/`)
- `assets/models/buddy.glb`: Model 3D asli karakter *The Cup Tip* disalin utuh tanpa perubahan geometri.
- `assets/hero_cuptip_kayangan.jpg`: Referensi visual resmi Ksatria The Cup Tip Kayangan.
- `CupTipPlayer.gd`: Menggunakan `buddy.glb` asli dilengkapi aksesoris Ksatria Kayangan (Mahkota Emas Garuda di `Head`, Keris Petir di `ArmR`, Perisai Bundar Nusantara di `ArmL`, Kain Batik Parang Merah-Emas di pinggang), 5 HP, coyote time `0.16s`, jump buffer `0.18s`, double jump, dash, stomp musuh, sundul blok `?`, tembak Spark.
- `SkyKingdomTextures.gd`: Generator `ImageTexture` prosedural (marmer istana berurat emas, permadani rumput kayangan, pilar marmer berukir emas, awan berlapis, peti harta kerajaan, jembatan kristal).
- `MysteryBlock.gd`: Peti harta `?` kerajaan kayangan — disundul dari bawah untuk hadiah Koin (+5), Nyawa (`♥`), atau Shield (`★`).
- `AdventureCoin.gd`: Koin emas 3D berputar di jalur lompatan.
- `AdventureEnemy.gd`: Musuh patroli darat & terbang dengan kecepatan ramah & hitbox injak forgiving.
- `SparkProjectile.gd`: Proyektil memantul ala Fireball Mario.
- `MovingPlatform.gd`: Jembatan kristal melayang lebar (`4.2` unit) & pelan.
- `GoalFlag.gd`: Bendera Checkpoint tengah stage & Tiang Bendera Finish.
- `AdventureLevelBuilder.gd`: 3 Stage ramah bertema Kayangan (*Taman Awan Kayangan*, *Jembatan Pelangi Senja*, *Istana Mahkota Kayangan*) lengkap dengan gapura emas, pulau awan, dan kastil kayangan di latar belakang.

## 4. CI/CD Build APK Otomatis (GitHub Actions)
- `.github/workflows/build-apk.yml`: `gdtoolkit` check, Godot 4.5.2-stable headless export, Release Keystore signing, publish GitHub Release + prune release lama, kirim direct APK link ke Telegram, dan cleanup temp artifacts.
