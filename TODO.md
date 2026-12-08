# TODO — NUSANTARA: Warriors of the Two Worlds

Status Versi: `0.2.1` (Build Code `3` — Sculpted Realistic Nusantara Warriors + Batik/Metal Textures + 3D Glass Controls + Active AI)

## Milestone 1 — Core Prototype & Android Controls
- [x] Setup project Godot 4.5 (`GL Compatibility`, 60 FPS physics, Input Map, 3D Physics Layer Names)
- [x] Buat Resource class modular (`FighterData`, `AttackData`, `SkillData`, `ArenaData`) + data awal
- [x] Bangun Arena prototype 3D `CandiArunika.tscn` (gaya Modern PSX Remake)
- [x] Bangun `FighterBase.tscn` + `CharacterModel` prosedural + `AnimationPlayer` + `AnimationTree` + `Hitbox` + `Hurtbox` + `StateMachine`
- [x] Implementasi movement 2.5D & `CameraController` dynamic zoom
- [x] Upgrade `MobileControls` ke **3D Glass Multi-Touch UI ala The Cup Tip** (extrude 3D, bevel, specular highlight, ikon vektor tajam, radial cooldown, haptic)
- [x] Setup GitHub Actions CI/CD (Signed Release APK, GitHub Release, Prune old release, Telegram notify, Cleanup temp artifacts)

## Milestone 2 & 3 — Real-Time Combat, Combo, Guard & VFX
- [x] Tambah `FighterMoveset.gd`, `CombatVFX.gd` (slash arc, hit spark, guard ring), dan 7 animasi combat baru
- [x] Tambah `AttackState.gd` (frame-accurate startup/active/recovery 60 FPS + combo cancel `L->L->H`, `L->H`, `Jump->Atk`, `Dash->Atk`, `Special`)
- [x] Tambah `GuardState.gd` (block chip damage + Perfect Guard 0.18s + Counter), `HitstunState.gd`, `KnockdownState.gd`, `KOState.gd`
- [x] Hubungkan hit resolution, HP/Energy, Hitstop, Camera Shake, Combo Counter, K.O. & tombol `REMATCH`

## Milestone 4 — AI Opponent & Match Flow
- [x] Implementasi `AIFighterController.gd` (Easy / Normal / Hard, spacing jarak, block/dodge adil, combo, special attack, jeda manusiawi) + tombol toggle AI di HUD
- [ ] Implementasi sistem Best-of-3 Ronde penuh (`Round 1/2/3`, indikator bulat ronde menang)

## Milestone 5 — Roster, Arenas & Modes
- [ ] Tambah Sekar (Tirta), Raksa (Bumi), Niskala (Surya)
- [ ] Tambah Arena: Hutan Wening, Gunung Bara, Segara Niskala, Kahyangan Retak
- [ ] Tambah Character Select, Arena Select, dan Arcade Mode

## Milestone 6 — Polish, Audio, VFX & Play Store
- [ ] Tambah SFX pukulan/tebasan/guard & BGM gamelan-modern per arena
- [ ] Optimasi lanjutan Android & build AAB Play Store
