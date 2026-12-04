extends Control

@onready var back_btn: TextureButton = %BackButton

func _ready() -> void:
	back_btn.pressed.connect(_on_back_button_pressed)
	
func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	get_tree().change_scene_to_file("res://Scene/MainMenu.tscn")
