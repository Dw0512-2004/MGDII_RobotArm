extends Control

@onready var best_score_label: Label = %BestScoreLabel
@onready var play_btn: TextureButton = %PlayButton
@onready var quit_btn: TextureButton = %QuitButton
@onready var help_btn: TextureButton = %HelpButton
@onready var settings_btn: TextureButton = %SettingsButton
@onready var credits_btn: TextureButton = %CreditsButton

func _ready() -> void:
	get_tree().paused = false
	if best_score_label:
		best_score_label.text = "BEST SCORE: " + str(AudioManager.best_score)
	play_btn.pressed.connect(_on_play_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	help_btn.pressed.connect(_on_help_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	credits_btn.pressed.connect(_on_credits_pressed)

func _on_play_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	get_tree().change_scene_to_file("res://Scene/arm.tscn")

func _on_help_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	get_tree().change_scene_to_file("res://Scene/UI/HowToPlay.tscn")

func _on_settings_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	get_tree().change_scene_to_file("res://Scene/UI/AudioSettings.tscn")

func _on_credits_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	get_tree().change_scene_to_file("res://Scene/UI/Credits.tscn")

func _on_quit_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()
