# PLAN — Petualangan The Cup Tip (Spin-Off 2.5D Platformer)

## 1. Ringkasan Proyek
- **Judul**: Petualangan The Cup Tip (Spin-Off semesta *The Cup Tip*)
- **Genre**: 2.5D Side-Scrolling Platformer ala Super Mario
- **Engine**: Godot 4.5 (`GL Compatibility`, 60 FPS Android)
- **Main Scene**: `res://scenes/adventure/CupTipAdventure.tscn`

## 2. Arsitektur Scene Utama (`CupTipAdventure.tscn`)
```
CupTipAdventure (Node3D + AdventureGameManager.gd)
├── LevelBuilder (Node3D + AdventureLevelBuilder.gd — 3 Stage)
├── CupTipPlayer (CharacterBody3D + CupTipPlayer.gd — Maskot Copper Cap Tip)
├── AdventureCamera (Node3D + AdventureCamera.gd — Side-scroll + look-ahead + shake)
│   └── Camera3D
├── AdventureHUD (CanvasLayer + AdventureHUD.gd — HP ♥, Shield, Koin, Skor, Timer, Overlay)
└── AdventureControls (CanvasLayer + AdventureControls.gd — 3D Glass Multi-Touch ala The Cup Tip)
```

## 3. Gameplay & Entitas (`scripts/adventure/`)
- `CupTipPlayer.gd`: Maskot 3D Copper Cap Tip, variable jump, coyote time, jump buffer, double jump, dash, stomp musuh, sundul blok `?`, tembak Weld-Spark.
- `MysteryBlock.gd`: Peti `?` khas The Cup Tip — disundul dari bawah untuk hadiah Koin (+5), Nyawa (`♥`), atau Shield (`★`).
- `AdventureCoin.gd`: Koin emas 3D berputar di jalur lompatan.
- `AdventureEnemy.gd`: **Slag-Bot** (patroli darat) & **Weld-Drone** (terbang sinus) — bisa dikalahkan dengan injak dari atas atau tembakan Spark.
- `SparkProjectile.gd`: Proyektil percikan las memantul ala Fireball Mario.
- `MovingPlatform.gd`: Platform bergerak mulus (horizontal/vertikal).
- `GoalFlag.gd`: Bendera Checkpoint tengah stage & Tiang Bendera Finish.
- `AdventureLevelBuilder.gd`: 3 Stage lengkap (*World 1-1 Pulau Tembaga*, *World 1-2 Pabrik Senja*, *World 1-3 Benteng Bara*).

## 4. CI/CD Build APK Otomatis (GitHub Actions)
- `.github/workflows/build-apk.yml`: `gdtoolkit` check, Godot 4.5.2-stable headless export, Release Keystore signing, publish GitHub Release + prune release lama, kirim direct APK link ke Telegram, dan cleanup temp artifacts.
