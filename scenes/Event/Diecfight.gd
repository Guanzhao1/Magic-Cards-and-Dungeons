extends "res://scenes/Event/EventBase.gd"

@onready var btn_1: Button = $"1"
@onready var btn_3: Button = $"3"
@onready var btn_5: Button = $"5"
@onready var exit_button: Button = $ExitButton
@onready var text_label: Label = $text

var map
var bet_count: int = 0
var max_bets: int = 3

func _ready():
	super._ready()

	map = get_tree().root.get_node_or_null("Map")

	text_label.text = "How much do you want to bet? (0/3)"

	btn_1.pressed.connect(func(): _on_bet_pressed(1))
	btn_3.pressed.connect(func(): _on_bet_pressed(3))
	btn_5.pressed.connect(func(): _on_bet_pressed(5))
	exit_button.pressed.connect(Callable(self, "_on_exit_pressed"))

	update_buttons()


func update_buttons():
	if not map:
		return

	if bet_count >= max_bets:
		btn_1.visible = false
		btn_3.visible = false
		btn_5.visible = false
		return

	btn_1.visible = true
	btn_3.visible = true
	btn_5.visible = true

	btn_1.disabled = map.money < 1
	btn_3.disabled = map.money < 3
	btn_5.disabled = map.money < 5


func _on_bet_pressed(amount: int):
	if not map:
		return

	if bet_count >= max_bets:
		return

	if map.money < amount:
		text_label.text = "Not enough money! (" + str(bet_count) + "/3)"
		update_buttons()
		return

	bet_count += 1

	var win := randf() < 0.6

	if win:
		map.add_money(amount)
		text_label.text = "You win " + str(amount) + " money. try again?(" + str(bet_count) + "/3)"
	else:
		map.add_money(-amount)
		text_label.text = "You lose " + str(amount) + " money. try again?(" + str(bet_count) + "/3)"

	update_buttons()

	if bet_count >= max_bets:
		text_label.text += "\nNo more bets. Please leave."
