# PLAN — NUSANTARA: Warriors of the Two Worlds

## 1. Ringkasan Proyek
- **Judul**: NUSANTARA: Warriors of the Two Worlds
- **Genre**: 3D Arcade Fighting (Perspektif 2.5D)
- **Engine**: Godot 4.5 (`GL Compatibility` untuk performa mobile Android optimal 30–60 FPS)
- **Bahasa**: GDScript (typed, modular, berbasis Resource)
- **Visual Direction**: Modern PSX Remake — low-poly modern dengan siluet kuat, palet warna sinematik Nusantara, lighting hemat GPU.
- **Target**: Single-player (Versus AI & Arcade Mode prioritas awal) dengan arsitektur input/state terpisah agar siap diperluas ke multiplayer di masa depan.

## 2. Arsitektur Scene & Node

### Main Scene: `res://scenes/game/FightingGame.tscn`
```
FightingGame (Node3D)
├── Arena (Instance: CandiArunika.tscn)
├── CameraController (Node3D + CameraController.gd)
│   └── Camera3D
├── FighterPlayer (Instance: FighterBase.tscn — fighter_data: jati.tres, slot: 1)
├── FighterOpponent (Instance: FighterBase.tscn — fighter_data: dummy.tres, slot: 2)
├── FightManager (Node + FightManager.gd)
├── RoundManager (Node + RoundManager.gd)
├── ComboManager (Node + ComboManager.gd)
├── HitboxManager (Node + HitboxManager.gd)
├── AudioManager (Node + AudioManager.gd)
├── FightingHUD (Instance: FightingHUD.tscn)
└── MobileControls (Instance: MobileControls.tscn)
```

### Fighter Scene: `res://scenes/fighter/FighterBase.tscn`
```
FighterBase (CharacterBody3D + FighterController.gd)
├── CollisionShape3D (CapsuleShape3D — berdiri/crouch dinamis)
├── CharacterModel (Node3D — diisi FighterVisualBuilder.gd atau .glb)
├── AnimationPlayer (diisi AnimationLibrary prosedural / .glb)
├── AnimationTree (AnimationNodeStateMachine dengan crossfade 0.08s)
├── Hitbox (Area3D + Hitbox.gd + CollisionShape3D)
├── Hurtbox (Area3D + Hurtbox.gd + CollisionShape3D)
└── StateMachine (Node + FighterStateMachine.gd)
    ├── Idle (IdleState.gd)
    ├── Move (MoveState.gd)
    ├── Jump (JumpState.gd)
    ├── Crouch (CrouchState.gd)
    ├── Dash (DashState.gd)
    └── Dodge (DodgeState.gd)
```

## 3. Peta File & Hubungan Antar-Script
- **Data Resources (`scripts/resources/`)**:
  - `FighterData.gd` (`data/fighters/jati.tres`, `dummy.tres`): stats, palet warna, skill & attack list.
  - `AttackData.gd`: frame data (startup/active/recovery berbasis 60 FPS), damage, knockback, stun, ukuran & posisi hitbox.
  - `SkillData.gd`: cooldown, energy cost, VFX color, referensi `AttackData`.
  - `ArenaData.gd` (`data/arenas/candi_arunika.tres`): batas kiri/kanan arena, titik spawn, warna langit/kabut.
- **Koordinasi (`scripts/managers/`)**:
  - `FightManager.gd`: mengikat `FighterPlayer`, `FighterOpponent`, `CameraController`, `MobileControls`, `FightingHUD`, `RoundManager`, `ComboManager`, `HitboxManager`, `AudioManager`.
  - `HitboxManager.gd`: mendaftarkan `Hitbox.hit_landed` dari kedua fighter dan meneruskan event `hit_confirmed` (aktif penuh di Milestone 2).
- **Input & Mobile (`scripts/input/`)**:
  - `MobileControls.gd`: multi-touch virtual joystick + 4 tombol aksi (`LIGHT`, `HEAVY`, `SPEC`, `GUARD`) + cooldown visual + haptic Android.
  - `InputBuffer.gd`: antrean input berjendela waktu (`0.18s`), prioritas (`SPECIAL > HEAVY > LIGHT > DODGE > DASH > JUMP > GUARD`), serta deteksi tap vs hold.
- **Combat & Visual (`scripts/fighter/`, `scripts/arena/`, `scripts/camera/`)**:
  - `FighterController.gd`: mengunci gerak di bidang 2.5D (`Z = 0`), auto-facing ke lawan, pushbox separation, menerima input gabungan keyboard & touchscreen.
  - `FighterVisualBuilder.gd` & `FighterAnimationSetup.gd`: membangun rig low-poly Nusantara dan `AnimationTree` StateMachine secara prosedural sehingga prototype langsung berjalan tanpa aset eksternal hilang.
  - `CameraController.gd`: tracking midpoint + dynamic zoom berdasarkan jarak horizontal & ketinggian lompatan + trauma camera shake.

## 4. Collision Layers (3D Physics)
| Layer | Nama | Fungsi |
|---|---|---|
| 1 | `ArenaWorld` | Lantai & batas fisik arena |
| 2 | `FighterBody` | `CharacterBody3D` fighter (mask: Layer 1) |
| 3 | `P1Hurtbox` | `Hurtbox` milik Player 1 |
| 4 | `P2Hurtbox` | `Hurtbox` milik Player 2 |
| 5 | `P1Hitbox` | `Hitbox` milik Player 1 (mask: Layer 4) |
| 6 | `P2Hitbox` | `Hitbox` milik Player 2 (mask: Layer 3) |

## 5. CI/CD Build APK Otomatis (GitHub Actions)
- **Workflow**: `.github/workflows/build-apk.yml` (pola identik dengan `3d-ludo`)
- **Engine CI**: `Godot 4.5.2-stable` + Export Templates (di-cache via `actions/cache@v4`) + Java 17 (Temurin)
- **Quality Gate**: `gdtoolkit==4.*` (`tools/check_gd.py`) + grep `SCRIPT ERROR:` saat headless export
- **Signing Keystore**: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` (fallback debug keystore bila belum diset)
- **Rilis & Notifikasi**: Publish ke GitHub Releases + Prune release lama + kirim direct link APK ke Telegram (`TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`)
- **Cleanup**: Hapus file temp & seluruh workflow artifacts (`if: always()`) via `gh api`

## 6. Roadmap Milestone
- **Milestone 1 (Selesai)**: Project setup, Candi Arunika 3D prototype, Jati & Dummy Opponent, 2.5D dynamic camera, movement/jump/crouch/dash/dodge, AnimationTree, Android MobileControls & HUD.
- **Milestone 2 (Berikutnya)**: Light & Heavy Attack states (frame-accurate startup/active/recovery), Hitbox activation, Damage & HP system, Hitstun, Knockback, Knockdown & Camera Shake.
- **Milestone 3**: Combo system (`L->L->H`, `L->H`, `Jump->H`, `Dir+Atk`), Guard, Perfect Guard, Counter Attack, Special & Ultimate Skill (Bayu Slash).
- **Milestone 4**: AI Fighter (Easy/Normal/Hard dengan jarak, jeda manusiawi, block & combo), Round Manager penuh (Best of 3), KO/Victory/Defeat flow.
- **Milestone 5**: Roster lengkap (Sekar, Raksa, Niskala), 4 Arena tambahan (Hutan Wening, Gunung Bara, Segara Niskala, Kahyangan Retak), Character/Arena Select, Arcade Mode.
- **Milestone 6**: Optimasi Android (texture atlas, LOD/polygon budget), SFX & BGM Nusantara, VFX elemental, Build APK/AAB Android.
