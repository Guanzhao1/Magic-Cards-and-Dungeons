class_name BattleUI
extends CanvasLayer

@export var char_stats: CharacterStats : set = _set_char_stats

@onready var hand: Hand = $hand as Hand
@onready var mana_ui = $ManaUI as ManaUI
@onready var end_turn_button: Button = %EndTurnButton



func _ready() -> void:
	Events.player_hand_drawn.connect(_on_player_hand_drawn)
	Events.enemy_damaged.connect(_on_enemy_damaged)
	
	end_turn_button.pressed.connect(_on_end_turn_button_pressed)
	

func _set_char_stats(value: CharacterStats) -> void:
	char_stats = value
	mana_ui.char_stats = char_stats
	hand.char_stats = char_stats

func _on_player_hand_drawn() -> void:
	end_turn_button.disabled = false
	
func _on_end_turn_button_pressed() -> void:
	end_turn_button.disabled = true	
	Events.player_turn_ended.emit()


func _on_enemy_damaged(enemy: Enemy, amount: int) -> void:
	show_damage_text(enemy, amount)


func show_damage_text(enemy: Enemy, amount: int) -> void:
	var label := Label.new()
	label.text = "-" + str(amount)
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", Color(1, 0.1, 0.1))

	add_child(label)

	label.global_position = enemy.global_position + Vector2(-20, -80)

	var tween := create_tween()
	tween.tween_property(label, "global_position", label.global_position - Vector2(0, 80), 0.8)
	tween.parallel().tween_property(label, "modulate", Color(1, 1, 1, 0), 0.8)
	tween.tween_callback(label.queue_free)
