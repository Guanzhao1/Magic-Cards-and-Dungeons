class_name ManaUI
extends Panel

@export var char_stats: CharacterStats : set = _set_char_stats

@onready var mana_texture: TextureRect = $ManaTexture

var mana_textures: Array[Texture2D] = [
	preload("res://assets/mana/mana0.png"),
	preload("res://assets/mana/mana1.png"),
	preload("res://assets/mana/mana2.png"),
	preload("res://assets/mana/mana3.png"),
	preload("res://assets/mana/mana4.png"),
	preload("res://assets/mana/mana5.png"),
	preload("res://assets/mana/mana6.png")
]

func _ready() -> void:
	char_stats.mana = 5

func _set_char_stats(value: CharacterStats) -> void:
	char_stats = value

	if char_stats == null:
		return

	if not char_stats.stats_changed.is_connected(_on_stats_changed):
		char_stats.stats_changed.connect(_on_stats_changed)

	if not is_node_ready():
		await ready

	_on_stats_changed()


func _on_stats_changed() -> void:
	var mana_value: int = clamp(char_stats.mana, 0, 6)
	mana_texture.texture = mana_textures[mana_value]
