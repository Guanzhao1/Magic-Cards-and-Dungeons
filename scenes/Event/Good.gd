extends "res://scenes/Event/EventBase.gd"

@onready var add_money_btn: Button = $Addfivedollars
@onready var add_health_btn: Button = $Addfivehealth
@onready var remove_card_btn: Button = $Removeonecard
@onready var exit_btn: Button = $ExitButton


func _ready():
	super._ready()

	add_money_btn.pressed.connect(_on_add_money_pressed)
	add_health_btn.pressed.connect(_on_add_health_pressed)
	remove_card_btn.pressed.connect(_on_remove_card_pressed)

	exit_btn.pressed.connect(_on_exit_pressed)
	exit_btn.visible = false


func _on_add_money_pressed():
	var map = get_tree().root.get_node_or_null("Map")
	if map and map.has_method("add_money"):
		map.add_money(5)

	_after_choice()


func _on_add_health_pressed():
	var map = get_tree().root.get_node_or_null("Map")
	if map:
		map.player_health = 30

		if map.has_method("update_health_display"):
			map.update_health_display()

	_after_choice()


func _on_remove_card_pressed():
	EnemyQueue.replace_first_enemy_with_slime()

	_after_choice()


func _after_choice():
	hide_choice_buttons()
	show_exit_button()


func hide_choice_buttons():
	add_money_btn.visible = false
	add_health_btn.visible = false
	remove_card_btn.visible = false


func show_exit_button():
	exit_btn.visible = true
