class_name Enemy
extends Node2D

@export var stats: EnemyStats : set = set_enemy_stats

@export var damage_icon: Texture2D
@export var enemy_mana_icon: Texture2D
@export var block_icon: Texture2D
@export var heal_icon: Texture2D

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var stats_ui: StatsUI = $StatsUI as StatsUI
@onready var intent_ui: EnemyIntentUI = $EnemyIntentUI as EnemyIntentUI

var enemy_action_picker: EnemyActionPicker
var current_action: EnemyAction : set = set_current_action

var last_block: int = 0 #专门给石头人的变量，排面有没有

func set_current_action(value: EnemyAction) -> void:
	current_action = value
	update_action()


func _ready() -> void:
	add_to_group("enemies")


func set_enemy_stats(value: EnemyStats) -> void:
	stats = value.create_instance()

	if not stats.stats_changed.is_connected(update_stats):
		stats.stats_changed.connect(update_stats)
		stats.stats_changed.connect(update_action)

	update_enemy()


func setup_ai() -> void:
	if enemy_action_picker:
		enemy_action_picker.queue_free()
	
	var new_action_picker: EnemyActionPicker = stats.ai.instantiate()
	add_child(new_action_picker)
	enemy_action_picker = new_action_picker
	enemy_action_picker.enemy = self


func update_stats() -> void:
	stats_ui.update_stats(stats)


func update_action() -> void:
	if not enemy_action_picker:
		return
		
	if current_action == null:
		current_action = enemy_action_picker.get_action()
		print(current_action)
		return

	if intent_ui and current_action.has_method("get_intent_data"):
		var intent_data = current_action.get_intent_data()
		intent_ui.show_intent(intent_data)


func update_enemy() -> void:
	if not stats is Stats:
		return
	if not is_inside_tree():
		await ready

	sprite_2d.texture = stats.art
	sprite_2d.scale = Vector2.ONE * stats.visual_scale
	
	setup_ai()
	update_stats()
	update_action()


func do_turn() -> void:
	last_block = stats.block#石头人专用
	stats.block = 0
	
	if not current_action:
		return
	
	current_action.perform_action()


func take_damage(damage: int) -> void:
	if stats.health <= 0:
		return

	stats.take_damage(damage)

	if stats.health <= 0:
		queue_free()


func set_block(set: int) -> void:
	stats.block = set
