extends Node

var bgm_player: AudioStreamPlayer
var sfx_players: Dictionary = {}

var master_volume: float = 0.85
var music_volume: float = 0.75
var sfx_volume: float = 0.90
var best_score: int = 0

const SAVE_PATH := "user://robot_arm_save.cfg"

const SFX_FILES := {
	"ui_click": "res://Audio/ui_click.wav",
	"ui_back": "res://Audio/ui_back.wav",
	"claw_grab": "res://Audio/claw_grab.wav",
	"claw_release": "res://Audio/claw_release.wav",
	"item_grabbed": "res://Audio/item_grabbed.wav",
	"score_success": "res://Audio/score_success.wav",
	"score_wrong": "res://Audio/score_wrong.wav",
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_buses()
	_setup_players()
	load_settings()
	play_bgm()

func _setup_audio_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")

func _setup_players() -> void:
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Music"
	var bgm_stream = load("res://Audio/bgm_loop.wav")
	if bgm_stream is AudioStreamWAV:
		bgm_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm_stream.loop_begin = 0
		bgm_stream.loop_end = int(bgm_stream.get_length() * bgm_stream.mix_rate)
	bgm_player.stream = bgm_stream
	add_child(bgm_player)

	for key in SFX_FILES.keys():
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		player.stream = load(SFX_FILES[key])
		add_child(player)
		sfx_players[key] = player

func play_bgm() -> void:
	if bgm_player and not bgm_player.playing:
		bgm_player.play()

func play_sfx(sfx_name: String) -> void:
	if sfx_players.has(sfx_name):
		var p: AudioStreamPlayer = sfx_players[sfx_name]
		p.stop()
		p.play()

func set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx != -1:
		var clamped := clampf(linear_val, 0.0001, 1.0)
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped))
		AudioServer.set_bus_mute(idx, linear_val <= 0.001)
	match bus_name:
		"Master": master_volume = linear_val
		"Music": music_volume = linear_val
		"SFX": sfx_volume = linear_val
	save_settings()

func submit_score(new_score: int) -> bool:
	if new_score > best_score:
		best_score = new_score
		save_settings()
		return true
	return false

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("progress", "best_score", best_score)
	cfg.save(SAVE_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		master_volume = cfg.get_value("audio", "master", 0.85)
		music_volume = cfg.get_value("audio", "music", 0.75)
		sfx_volume = cfg.get_value("audio", "sfx", 0.90)
		best_score = cfg.get_value("progress", "best_score", 0)
	set_bus_linear("Master", master_volume)
	set_bus_linear("Music", music_volume)
	set_bus_linear("SFX", sfx_volume)
