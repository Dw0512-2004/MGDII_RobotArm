extends Control

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var master_val_label: Label = %MasterValueLabel
@onready var music_val_label: Label = %MusicValueLabel
@onready var sfx_val_label: Label = %SFXValueLabel
@onready var back_btn: TextureButton = %BackButton

func _ready() -> void:
	master_slider.value = AudioManager.master_volume
	music_slider.value = AudioManager.music_volume
	sfx_slider.value = AudioManager.sfx_volume
	_update_labels()

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	sfx_slider.drag_ended.connect(_on_sfx_drag_ended)
	back_btn.pressed.connect(_on_back_pressed)

func _update_labels() -> void:
	master_val_label.text = str(int(round(master_slider.value * 100.0))) + "%"
	music_val_label.text = str(int(round(music_slider.value * 100.0))) + "%"
	sfx_val_label.text = str(int(round(sfx_slider.value * 100.0))) + "%"

func _on_master_changed(val: float) -> void:
	AudioManager.set_bus_linear("Master", val)
	_update_labels()

func _on_music_changed(val: float) -> void:
	AudioManager.set_bus_linear("Music", val)
	_update_labels()

func _on_sfx_changed(val: float) -> void:
	AudioManager.set_bus_linear("SFX", val)
	_update_labels()

func _on_sfx_drag_ended(_changed: bool) -> void:
	AudioManager.play_sfx("ui_click")

func _on_back_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	get_tree().change_scene_to_file("res://Scene/UI/MainMenu.tscn")
