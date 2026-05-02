extends "res://scenes/Event/EventBase.gd"

@onready var btn_0: Button = $"0"
@onready var btn_2: Button = $"2"
@onready var btn_4: Button = $"4"
@onready var exit_btn: Button = $ExitButton
@onready var reward_card_ui: CardUI = $RewardCardUI
@onready var text_label: Label = $text

var map


func _ready():
	super._ready()

	map = get_tree().root.get_node_or_null("Map")

	text_label.text = "How much money do you want to offer\n to the divine statue?"

	btn_0.pressed.connect(func(): _on_offer_pressed(0))
	btn_2.pressed.connect(func(): _on_offer_pressed(2))
	btn_4.pressed.connect(func(): _on_offer_pressed(4))
	exit_btn.pressed.connect(_on_exit_pressed)

	exit_btn.visible = false
	reward_card_ui.visible = false
	reward_card_ui.disabled = true
	reward_card_ui.playable = false

	update_buttons()


func update_buttons():
	if not map:
		return

	btn_2.disabled = map.money < 2
	btn_4.disabled = map.money < 4


func _on_offer_pressed(amount: int):
	if not map:
		return

	if map.money < amount:
		text_label.text = "You do not have enough money."
		update_buttons()
		return

	if amount == 0:
		text_label.text = "You leave this place."

	elif amount == 2:
		map.add_money(-2)
		var card_path := "res://characters/mage/cards/mage_holy_light.tres"
		add_card_to_deck(card_path)
		show_reward_card(card_path)
		text_label.text = "Sacred magic has joined your deck."

	elif amount == 4:
		map.add_money(-4)
		var card_path := "res://characters/mage/cards/mage_holy_light_max.tres"
		add_card_to_deck(card_path)
		show_reward_card(card_path)
		text_label.text = "Powerful sacred magic has joined your deck."

	hide_offer_buttons()
	show_exit_button()


func show_reward_card(card_path: String):
	var card: Card = load(card_path)

	if card == null:
		print("警告：无法加载奖励卡牌: ", card_path)
		return

	reward_card_ui.card = card
	reward_card_ui.visible = true
	reward_card_ui.disabled = true
	reward_card_ui.playable = false


func add_card_to_deck(card_path: String):
	var deck_path = "res://characters/mage/mage_starting_deck.tres"
	var deck = load(deck_path)

	if deck == null:
		print("错误：无法加载卡组文件")
		return

	if not deck.has_method("add_card"):
		print("错误：卡组不支持 add_card")
		return

	var card: Card = load(card_path)

	if card == null:
		print("警告：无法加载卡牌: ", card_path)
		return

	deck.add_card(card)
	ResourceSaver.save(deck, deck_path)

	print("添加卡牌成功: ", card.cardName if "cardName" in card else card_path)
	print("当前卡组大小: ", deck.cards.size())


func hide_offer_buttons():
	btn_0.visible = false
	btn_2.visible = false
	btn_4.visible = false


func show_exit_button():
	exit_btn.visible = true
