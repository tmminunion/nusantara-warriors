# TODO — NUSANTARA: Warriors of the Two Worlds

Status Versi: `0.1.0-m1` (Milestone 1 Prototype Selesai)

## Milestone 1 — Core Prototype & Android Controls
- [x] Setup project Godot 4.5 (`GL Compatibility`, 60 FPS physics, Input Map, 3D Physics Layer Names)
- [x] Buat Resource class modular (`FighterData`, `AttackData`, `SkillData`, `ArenaData`) + data awal (`jati.tres`, `dummy.tres`, `candi_arunika.tres`)
- [x] Bangun Arena prototype 3D `CandiArunika.tscn` (gaya Modern PSX Remake, lighting senja, gerbang Candi Bentar, partikel bara ringan)
- [x] Bangun `FighterBase.tscn` dengan `CharacterBody3D`, `CharacterModel` prosedural, `AnimationPlayer`, `AnimationTree`, `Hitbox`, `Hurtbox`, dan `StateMachine`
- [x] Implementasi movement 2.5D: jalan maju/mundur, jump, crouch, dash (double-tap / double-flick), dodge (i-frames), auto-facing, pushbox
- [x] Implementasi `CameraController` 2.5D dengan tracking midpoint & dynamic zoom
- [x] Implementasi `MobileControls` Android (virtual joystick multi-touch, tombol Light/Heavy/Special/Guard, cooldown visual, tap/hold, haptic) + `InputBuffer`
- [x] Implementasi `FightingHUD` & seluruh manager (`FightManager`, `RoundManager`, `ComboManager`, `HitboxManager`, `AudioManager`)
- [x] Setup GitHub Actions CI/CD build APK otomatis (`.github/workflows/build-apk.yml`, `export_presets.cfg`, `tools/check_gd.py`) seperti `3d-ludo`
- [ ] Push ke repository GitHub & uji APK hasil build GitHub Actions di HP Android Aa

## Milestone 2 — Combat Foundation
- [ ] Tambah `AttackState.gd`, `HitstunState.gd`, `KnockdownState.gd`
- [ ] Buat data serangan `AttackData` Light & Heavy untuk Jati
- [ ] Aktifkan `Hitbox` tepat pada active frames & hubungkan ke `HitboxManager`
- [ ] Implementasi pengurangan HP, hit reaction, knockback, hitstop, dan camera shake

## Milestone 3 — Combo, Guard & Special Skill
- [ ] Implementasi chain combo (`L->L->H`, `L->H`, `Jump->H`, `Dir+Atk`)
- [ ] Implementasi `GuardState` (block, chip damage, Perfect Guard & Counter Attack)
- [ ] Implementasi Special Skill & Ultimate Skill Jati (Bayu Slash)

## Milestone 4 — AI Opponent & Match Flow
- [ ] Implementasi `AIFighterController` (Easy, Normal, Hard)
- [ ] Implementasi alur ronde penuh (`Round 1/2/3`, `FIGHT!`, `K.O.`, Victory/Defeat screen)

## Milestone 5 — Roster, Arenas & Modes
- [ ] Tambah Sekar (Tirta), Raksa (Bumi), Niskala (Surya)
- [ ] Tambah Arena: Hutan Wening, Gunung Bara, Segara Niskala, Kahyangan Retak
- [ ] Tambah Character Select, Arena Select, dan Arcade Mode

## Milestone 6 — Polish, Audio, VFX & Android APK
- [ ] Optimasi draw calls, shader/material mobile, profiler 60 FPS Android
- [ ] Tambah SFX pukulan/tebasan & BGM gamelan-modern per arena
- [ ] Build & uji APK release Android
