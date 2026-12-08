class_name GameSession
extends RefCounted
## Penyimpan pilihan sesi (tanpa autoload): arena yang dipilih di lobi dibaca oleh FightManager.

const MAIN_MENU_SCENE: String = "res://scenes/ui/MainMenu.tscn"
const FIGHT_SCENE: String = "res://scenes/game/FightingGame.tscn"

static var selected_arena: ArenaData = null
