extends "res://scenes/Event/EventBase.gd"

@onready var confirm_btn: Button = $ConfirmButton
@onready var take_deal_btn: Button = $TakeDealButton
@onready var exit_btn: Button = $ExitButton
@onready var text_label: Label = $text


func _ready():
	super._ready()

	confirm_btn.pressed.connect(_on_confirm_pressed)
	take_deal_btn.pressed.connect(_on_take_deal_pressed)

	exit_btn.pressed.connect(_on_exit_pressed)

	exit_btn.visible = false
	text_label.visible = false   # ✅ 一开始隐藏


# ❌ 选项1：只扣血
func _on_confirm_pressed():
	var map = get_tree().root.get_node_or_null("Map")
	if not map:
		return

	map.player_health -= 3

	text_label.text = "You left this place immediately.\n(-5HP)"
	text_label.visible = true   # ✅ 显示文本


	if map.player_health <= 0:
		await game_over(map)
		return

	_after_choice()


# 💰 选项2：扣血+加钱
func _on_take_deal_pressed():
	var map = get_tree().root.get_node_or_null("Map")
	if not map:
		return

	map.player_health -= 5
	map.add_money(5)

	text_label.text = "You took damage, but you gained 5 gold coins.\n(-5 HP, +5 Gold)"
	text_label.visible = true   # ✅ 显示文本


	if map.player_health <= 0:
		await game_over(map)
		return

	_after_choice()


# 💀 Game Over
func game_over(map):
	await get_tree().create_timer(0.5).timeout

	map.money = 0
	if map.money_display:
		map.money_display.text = "💰 0"

	get_tree().change_scene_to_file("res://scenes/GameOverScreen/GameOverScreen.tscn")


# ✅ 选择之后的统一处理
func _after_choice():
	confirm_btn.visible = false
	take_deal_btn.visible = false
	exit_btn.visible = true
