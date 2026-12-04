
extends Node

var bgm_player: AudioStreamPlayer
var sfx_players: Dictionary = {}

# DEFAULT SETTINGS
var master_volume: float = 0.85
var music_volume: float = 0.75
var sfx_volume: float = 0.90
var best_score: int = 0

const SAVE_PATH := "user://robot_arm_save.cfg"

# AUDIO RESOURCE UIDs
const BGM_UID := "uid://5b1nbp6bebgl"

const SFX_FILES := {
	"ui_click": "uid://2377mvxcvwkk",
	"ui_back": "uid://h6xqmy55nmyu",
	"claw_grab": "uid://c3dvhsp8ygvv0",
	"claw_release": "uid://m0utnrit2cgm",
	"item_grabbed": "uid://gaik8k4i5k0t",
	"score_success": "uid://bhh8oewoxwi0c",
	"score_wrong": "uid://b6l7flkc2pffl",
}

# INITIALISATION
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_setup_audio_buses()
	_setup_players()
	load_settings()
	play_bgm()

# AUDIO BUSES
func _setup_audio_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(
			AudioServer.bus_count - 1, "Music"
		)
		
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(
			AudioServer.bus_count - 1, "SFX"
		)

# LOAD AUDIO USING UID
func _load_audio(uid: String) -> AudioStream:
	if not ResourceLoader.exists(uid):
		push_warning("Audio UID not found: " + uid)
		return null
	
	var stream := ResourceLoader.load(uid) as AudioStream
	
	if stream == null:
		push_warning("Invalid audio resource: " + uid)
	
	return stream

# CREATE AUDIO PLAYERS
func _setup_players() -> void:
	
	# Background music
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Music"
	
	var bgm_stream := _load_audio(BGM_UID)
	
	# Enable background music looping
	if bgm_stream is AudioStreamWAV:
		bgm_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm_stream.loop_begin = 0
		bgm_stream.loop_end = int(
			bgm_stream.get_length() * bgm_stream.mix_rate
		)
	
	bgm_player.stream = bgm_stream
	add_child(bgm_player)

	# Sound effects
	for key in SFX_FILES.keys():
		var stream := _load_audio(SFX_FILES[key])
		
		if stream == null:
			continue
		
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		player.stream = stream
		
		add_child(player)
		sfx_players[key] = player

# BACKGROUND MUSIC
func play_bgm() -> void:
	if bgm_player and bgm_player.stream != null:
		if not bgm_player.playing:
			bgm_player.play()

# SOUND EFFECTS
func play_sfx(sfx_name: String) -> void:
	if sfx_players.has(sfx_name):
		var p: AudioStreamPlayer = sfx_players[sfx_name]
		p.stop()
		p.play()
	else:
		push_warning("Sound effect not found: " + sfx_name)

# VOLUME CONTROL
func set_bus_linear(
	bus_name: String,
	linear_val: float,
	should_save: bool = true
) -> void:
	
	var idx := AudioServer.get_bus_index(bus_name)
	var volume := clampf(linear_val, 0.0, 1.0)
	
	if idx != -1:
		var clamped := clampf(volume, 0.0001, 1.0)
		
		AudioServer.set_bus_volume_db(
			idx, linear_to_db(clamped)
		)
		
		AudioServer.set_bus_mute(
			idx, volume <= 0.001
		)
	
	match bus_name:
		"Master":
			master_volume = volume
		"Music":
			music_volume = volume
		"SFX":
			sfx_volume = volume
	
	if should_save:
		save_settings()

# HIGH SCORE SYSTEM
func submit_score(new_score: int) -> bool:
	if new_score > best_score:
		best_score = new_score
		save_settings()
		return true
	
	return false

# SAVE SETTINGS
func save_settings() -> void:
	var cfg := ConfigFile.new()
	
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("progress", "best_score", best_score)
	
	var error := cfg.save(SAVE_PATH)
	
	if error != OK:
		push_warning("Failed to save settings: " + str(error))

# LOAD SETTINGS
func load_settings() -> void:
	var cfg := ConfigFile.new()
	
	if cfg.load(SAVE_PATH) == OK:
		master_volume = cfg.get_value("audio", "master", 0.85)
		music_volume = cfg.get_value("audio", "music", 0.75)
		sfx_volume = cfg.get_value("audio", "sfx", 0.90)
		best_score = cfg.get_value("progress", "best_score", 0)
	
	set_bus_linear("Master", master_volume, false)
	set_bus_linear("Music", music_volume, false)
	set_bus_linear("SFX", sfx_volume, false)
