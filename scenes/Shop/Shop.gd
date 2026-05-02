extends Control

signal shop_closed

@onready var card_container = $CardContainer
@onready var close_button = $CloseButton
@onready var background = $TextureRect

var map_node: Node = null
var deck_path = "res://characters/mage/mage_starting_deck.tres"
var available_cards: Array = []
var card_prices: Array = []

func _ready():
	# 等待一帧确保布局完成
	await get_tree().process_frame
	
	# 获取视口大小
	var viewport_size = get_viewport().get_visible_rect().size
	
	# 获取地图节点
	map_node = get_tree().root.get_node_or_null("Map")
	
	# 让背景填满全屏
	if background:
		background.set_anchors_preset(Control.PRESET_FULL_RECT)
		background.size = Vector2.ZERO
	
	# 添加 SHOP 标题
	var title_label = Label.new()
	title_label.text = "🏪  S H O P  🏪"
	title_label.add_theme_font_size_override("font_size", 48)
	title_label.add_theme_color_override("font_color", Color(0.3, 0.5, 1.0))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.position = Vector2(viewport_size.x / 2 - 150, 30)
	title_label.size = Vector2(300, 70)
	add_child(title_label)
	move_child(title_label, get_child_count() - 1)
	
	# 设置 CardContainer
	if card_container:
		card_container.set_anchors_preset(Control.PRESET_CENTER)
		card_container.position = Vector2(viewport_size.x / 2 - 460, 120)
		card_container.size = Vector2(920, 320)
		card_container.add_theme_constant_override("separation", 40)
	
	# 设置关闭按钮
	if close_button:
		close_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		var button_width = 200
		close_button.position = Vector2(viewport_size.x / 2 - button_width / 2, viewport_size.y - 100)
		close_button.size = Vector2(button_width, 50)
		close_button.text = "exit"
	
	print("玩家金钱: ", get_player_money())
	
	# 生成商店卡牌
	generate_shop_cards()
	
	# 关闭按钮
	if close_button:
		close_button.pressed.connect(_on_close_pressed)

func get_player_money() -> int:
	"""从Map获取玩家金钱"""
	if map_node and map_node.has_method("get_money"):
		return map_node.get_money()
	return 0

func deduct_player_money(amount: int):
	"""扣除玩家金钱（直接修改Map）"""
	if map_node:
		map_node.money -= amount
		if map_node.money_display:
			map_node.money_display.text = "💰 " + str(map_node.money)

func generate_shop_cards():
	available_cards.clear()
	card_prices.clear()
	
	var all_cards = get_all_available_cards()
	
	if all_cards.is_empty():
		print("没有可购买的卡牌")
		return
	
	all_cards.shuffle()
	var selected_cards = all_cards.slice(0, 4)
	var prices = [3, 3, 4, 5]
	
	for i in range(selected_cards.size()):
		available_cards.append(selected_cards[i])
		card_prices.append(prices[i])
		
		var card_button = create_shop_card_button(selected_cards[i], prices[i])
		card_container.add_child(card_button)

func get_all_available_cards() -> Array:
	var all_cards: Array = []
	var cards_folder = "res://characters/mage/cards/added_cards/"
	
	var dir = DirAccess.open(cards_folder)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres") and not file_name.begins_with("."):
				var card = load(cards_folder + file_name)
				if card:
					all_cards.append(card)
					print("找到卡牌: ", card.cardName if "cardName" in card else file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	
	print("共找到 ", all_cards.size(), " 张卡牌")
	return all_cards

func create_shop_card_button(card: Resource, price: int) -> Button:
	var button = Button.new()
	button.custom_minimum_size = Vector2(200, 300)
	
	var vbox = VBoxContainer.new()
	vbox.size = Vector2(200, 300)
	vbox.add_theme_constant_override("separation", 6)
	
	# 卡牌图片
	var texture_rect = TextureRect.new()
	texture_rect.custom_minimum_size = Vector2(180, 140)
	texture_rect.size = Vector2(180, 140)
	texture_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	if "card_image" in card and card.card_image:
		texture_rect.texture = card.card_image
	vbox.add_child(texture_rect)
	
	# 卡牌名称
	var name_label = Label.new()
	name_label.text = card.cardName if "cardName" in card else "?"
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_color_override("font_color", Color(1, 1, 1))
	vbox.add_child(name_label)
	
	# 卡牌费用
	var cost_label = Label.new()
	var card_cost = card.cost if "cost" in card else 0
	cost_label.text = "⚡ " + str(card_cost)
	cost_label.add_theme_font_size_override("font_size", 14)
	cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_label.add_theme_color_override("font_color", Color(0.5, 0.9, 1))
	vbox.add_child(cost_label)
	
	# 卡牌描述
	var desc_label = Label.new()
	if card.has_method("get_card_text"):
		var desc_text = card.get_card_text()
		desc_text = desc_text.replace("[center]", "").replace("[/center]", "")
		desc_label.text = desc_text
	else:
		desc_label.text = "无描述"
	desc_label.add_theme_font_size_override("font_size", 11)
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	desc_label.size = Vector2(190, 60)
	vbox.add_child(desc_label)
	
	# 价格标签
	var price_label = Label.new()
	price_label.text = "💰 " + str(price)
	price_label.add_theme_font_size_override("font_size", 20)
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_label.add_theme_color_override("font_color", Color(1, 0.8, 0))
	vbox.add_child(price_label)
	
	button.add_child(vbox)
	
	# 按钮样式
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.25)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.6, 0.6, 0.8)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	
	button.add_theme_stylebox_override("normal", style)
	
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color(0.25, 0.25, 0.35)
	hover_style.border_width_left = 2
	hover_style.border_width_right = 2
	hover_style.border_width_top = 2
	hover_style.border_width_bottom = 2
	hover_style.border_color = Color(1, 1, 0.8)
	hover_style.corner_radius_top_left = 10
	hover_style.corner_radius_top_right = 10
	hover_style.corner_radius_bottom_left = 10
	hover_style.corner_radius_bottom_right = 10
	button.add_theme_stylebox_override("hover", hover_style)
	
	button.pressed.connect(_on_buy_card.bind(card, price))
	
	return button

func _on_buy_card(card: Resource, price: int):
	var current_money = get_player_money()
	
	if current_money >= price:
		# 扣除金钱
		deduct_player_money(price)
		print("购买成功！花费: ", price, " 金币，剩余: ", get_player_money())
		
		# 添加卡牌到卡组
		add_card_to_deck(card)
		
		# 找到并移除这张卡牌按钮
		var index = available_cards.find(card)
		if index != -1:
			available_cards.remove_at(index)
			card_prices.remove_at(index)
			
			var buttons = card_container.get_children()
			if index < buttons.size():
				buttons[index].queue_free()
		
		if available_cards.is_empty():
			print("所有卡牌已售罄，商店关闭")
			_on_close_pressed()
	else:
		print("金币不足！需要: ", price, " 金币，当前: ", current_money)

func add_card_to_deck(card: Resource):
	var deck = load(deck_path)
	
	if deck and deck.has_method("add_card"):
		deck.add_card(card)
		ResourceSaver.save(deck, deck_path)
		var card_name = card.cardName if "cardName" in card else "未知"
		print("卡牌已加入卡组: ", card_name)
		print("当前卡组共 ", deck.cards.size(), " 张卡")
	else:
		print("错误：无法加载卡组文件")

func _on_close_pressed():
	print("关闭商店")
	shop_closed.emit()
	queue_free()
