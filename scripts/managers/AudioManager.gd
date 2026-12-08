class_name AudioManager
extends Node
## Pengelola SFX & BGM dengan pool ringan untuk performa Android (fondasi M1 -> penuh di M6).

@export var master_volume_db: float = 0.0
@export var sfx_pool_size: int = 6

var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	add_child(_bgm_player)

	for i in range(sfx_pool_size):
		var player := AudioStreamPlayer.new()
		player.name = "SFX_%d" % i
		add_child(player)
		_sfx_players.append(player)


func play_sfx(stream: AudioStream, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.pitch_scale = pitch_scale
			player.volume_db = volume_db + master_volume_db
			player.play()
			return


func play_bgm(stream: AudioStream, volume_db: float = -6.0) -> void:
	if stream == null:
		return
	_bgm_player.stream = stream
	_bgm_player.volume_db = volume_db + master_volume_db
	_bgm_player.play()
