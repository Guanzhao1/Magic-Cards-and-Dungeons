extends Node2D

# 添加战斗结束信号
signal battle_finished

@export var char_stats: CharacterStats

@onready var battle_ui: BattleUI = $battleUI as BattleUI
@onready var player_handler:PlayerHandler =  $PlayerHandler as PlayerHandler
@onready var enemy_handler:EnemyHandler = $EnemyHandler as EnemyHandler
@onready var player: Player = $Player as Player

#boss相关
var is_boss_battle: bool = false
var win_scene_path: String = "res://scenes/victory/victory.tscn"

# 添加按钮引用和战斗状态
var return_button: Button = null
var battle_ended: bool = false
var map_node: Node = null
var original_stats: CharacterStats

var current_health = 30

# 卡牌选择相关
var card_reward_panel: Panel = null

# 使用静态变量保存备份（所有实例共享）
static var static_initial_deck_cards: Array = []
static var static_is_backed_up: bool = false

func set_health(health):
	current_health = health

func get_health():
	return current_health

func _ready() -> void:
	# 只在第一次时备份（使用静态变量）
	if not static_is_backed_up:
		print("首次备份初始卡组")
		backup_initial_deck()
	
	map_node = get_tree().root.get_node_or_null("Map")
	original_stats = load("res://characters/mage/mage.tres")
	
	# 死亡按钮测试
	#add_test_death_button()
	
	# 创建实例用于战斗
	var new_stats: CharacterStats = original_stats.create_instance()
	new_stats.health = current_health
	
	battle_ui.char_stats = new_stats
	player.stats = new_stats
	
	#print("战斗开始，当前血量: ", new_stats.health, "/", new_stats.max_health)
	
	enemy_handler.child_order_changed.connect(_on_enemies_child_order_changed)
	Events.enemy_turn_ended.connect(_on_enemy_turn_ended)
	Events.player_turn_ended.connect(player_handler.end_turn)
	Events.player_hand_discarded.connect(enemy_handler.start_turn)
	Events.player_died.connect(_on_player_died)
	
	# 在这里取敌人并设置
	setup_enemy()
	

	start_battle(new_stats)
	

func set_boss_battle(value: bool) -> void:
	is_boss_battle = value
	
	
func setup_enemy() -> void:
	var next_enemy_stats = EnemyQueue.get_next_enemy()
	
	if next_enemy_stats == null:
		print("没有更多敌人了")
		return
	
	var enemy = enemy_handler.get_child(0) as Enemy
	if enemy:
		enemy.stats = next_enemy_stats
		print("本场敌人已设置: ", next_enemy_stats)

func add_test_death_button():
	"""添加测试用的死亡按钮"""
	var death_button = Button.new()
	death_button.text = "测试死亡"
	death_button.position = Vector2(10, 10)
	death_button.size = Vector2(100, 40)
	
	# 设置按钮样式
	var style = StyleBoxFlat.new()
	style.bg_color = Color(1, 0.2, 0.2)
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	death_button.add_theme_stylebox_override("normal", style)
	death_button.add_theme_color_override("font_color", Color(1, 1, 1))
	
	death_button.pressed.connect(_on_test_death_pressed)
	add_child(death_button)

func _on_test_death_pressed():
	"""测试死亡按钮点击处理"""
	print("测试死亡按钮被点击")
	_on_player_died()  # 直接调用死亡处理
	
	
func backup_initial_deck():
	"""备份初始卡组（只执行一次）"""
	if static_is_backed_up:
		print("备份已存在，跳过备份")
		return
	
	var deck_path = "res://characters/mage/mage_starting_deck.tres"
	var current_deck = load(deck_path)
	
	if current_deck and current_deck.cards is Array:
		static_initial_deck_cards.clear()
		for card in current_deck.cards:
			if card != null:
				var card_path = card.resource_path
				if card_path:
					static_initial_deck_cards.append(card_path)
					print("备份卡牌路径: ", card_path)
		
		static_is_backed_up = true
		print("备份初始卡组，共 ", static_initial_deck_cards.size(), " 张卡")
	else:
		print("错误：无法备份初始卡组")

func start_battle(stats: CharacterStats) -> void:
	enemy_handler.reset_enemy_actions()
	player_handler.start_battle(stats)

func _on_enemies_child_order_changed() -> void:
	if enemy_handler.get_child_count() == 0 and not battle_ended:
		print("Victory!")
		end_battle(true)

func _on_enemy_turn_ended() -> void:
	player_handler.start_turn()
	enemy_handler.reset_enemy_actions()

func _on_player_died() -> void:
	if not battle_ended:
		print("Game over")
		battle_ended = true
		game_over()

func end_battle(is_victory: bool) -> void:
	battle_ended = true
	
	if is_victory:
		if player and player.stats:
			current_health = player.stats.health
			print("胜利时血量: ", current_health)

		if is_boss_battle:
			await get_tree().create_timer(1.0).timeout
			get_tree().change_scene_to_file(win_scene_path)
			return

		var reward = randi_range(2, 4)
		if map_node and map_node.has_method("add_money"):
			map_node.add_money(reward)

		show_reward_text(reward)
		await get_tree().create_timer(1.0).timeout
		show_card_reward()

func game_over() -> void:
	print("=== 游戏结束，开始重置 ===")
	
	# 重置血量
	var mage = load("res://characters/mage/mage.tres")
	if mage:
		mage.health = mage.max_health
		ResourceSaver.save(mage, "res://characters/mage/mage.tres")
		print("游戏结束，重置血量: ", mage.health)
	
	# 重置卡组（使用静态备份）
	reset_deck_to_initial()
	
	# 重置金钱
	if map_node:
		map_node.money = 0
		if map_node.money_display:
			map_node.money_display.text = "💰 0"
	
	battle_ended = true
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/GameOverScreen/GameOverScreen.tscn")

func reset_deck_to_initial():
	"""使用备份的初始卡组重置"""
	print("=== 开始重置卡组 ===")
	print("备份卡牌路径数量: ", static_initial_deck_cards.size())
	
	# 打印所有备份的卡牌路径
	for i in range(static_initial_deck_cards.size()):
		print("备份路径 ", i, ": ", static_initial_deck_cards[i])
	
	if static_initial_deck_cards.is_empty():
		print("错误：备份卡组为空，无法重置！")
		return
	
	var deck_path = "res://characters/mage/mage_starting_deck.tres"
	var current_deck = load(deck_path)
	
	print("重置前卡组大小: ", current_deck.cards.size())
	print("重置前卡牌列表:")
	for card in current_deck.cards:
		print("  - ", card.cardName if "cardName" in card else "未知")
	
	if current_deck and current_deck.has_method("clear") and current_deck.has_method("add_card"):
		current_deck.clear()
		print("已清空卡组")
		
		# 从备份的路径重新加载卡牌
		for card_path in static_initial_deck_cards:
			var card = load(card_path)
			if card != null:
				current_deck.add_card(card)
				print("添加卡牌: ", card.cardName if "cardName" in card else card_path)
			else:
				print("警告：无法加载卡牌: ", card_path)
		
		ResourceSaver.save(current_deck, deck_path)
		print("重置后卡组大小: ", current_deck.cards.size())
		print("重置后卡牌列表:")
		for card in current_deck.cards:
			print("  - ", card.cardName if "cardName" in card else "未知")
	else:
		print("错误：无法重置卡组")
	print("=== 重置卡组结束 ===")

func show_reward_text(amount: int):
	var label = Label.new()
	label.text = "+" + str(amount) + " 💰"
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", Color(1, 0.8, 0))
	
	var viewport_size = get_viewport_rect().size
	label.position = Vector2(viewport_size.x / 2 - 100, viewport_size.y / 2 - 100)
	
	add_child(label)
	
	var tween = create_tween()
	tween.tween_property(label, "position", label.position - Vector2(0, 100), 1.0)
	tween.parallel().tween_property(label, "modulate", Color(1, 1, 1, 0), 1.0)
	tween.tween_callback(label.queue_free)

# ========== 卡牌选择相关函数 ==========

func show_card_reward():
	card_reward_panel = Panel.new()
	card_reward_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_reward_panel.size = Vector2.ZERO
	
	var dark_bg = ColorRect.new()
	dark_bg.color = Color(0, 0, 0, 0.8)
	dark_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark_bg.size = Vector2.ZERO
	card_reward_panel.add_child(dark_bg)
	
	var title = Label.new()
	title.text = "Select a card to add to your deck."
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1, 1, 1))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var viewport_size = get_viewport_rect().size
	title.position = Vector2(viewport_size.x / 2 - 200, 60)
	title.size = Vector2(400, 50)
	card_reward_panel.add_child(title)
	
	var cards = get_random_cards(3)
	
	var hbox = HBoxContainer.new()
	hbox.position = Vector2(viewport_size.x / 2 - 240, 120)
	hbox.size = Vector2(500, 240)
	hbox.add_theme_constant_override("separation", 15)
	card_reward_panel.add_child(hbox)
	
	for i in range(cards.size()):
		var card = cards[i]
		var card_button = create_card_button(card)
		hbox.add_child(card_button)
	
	add_child(card_reward_panel)

func get_random_cards(count: int) -> Array:
	var all_cards: Array = []
	var cards_folder = "res://characters/mage/cards/added_cards/"
	
	var dir = DirAccess.open(cards_folder)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var card = load(cards_folder + file_name)
				if card:
					all_cards.append(card)
					var card_name = card.cardName if "cardName" in card else file_name
					print("找到卡牌: ", card_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	
	print("共找到 ", all_cards.size(), " 张可获得的卡牌")
	
	if all_cards.is_empty():
		print("警告：没有找到卡牌")
		return []
	
	all_cards.shuffle()
	return all_cards.slice(0, count)

func create_card_button(card: Resource) -> Button:
	var button = Button.new()
	button.custom_minimum_size = Vector2(150, 220)
	button.size = Vector2(150, 220)
	
	var vbox = VBoxContainer.new()
	vbox.size = Vector2(150, 220)
	vbox.add_theme_constant_override("separation", 4)
	
	# 图片
	var texture_rect = TextureRect.new()
	texture_rect.custom_minimum_size = Vector2(130, 100)
	texture_rect.size = Vector2(130, 100)
	texture_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	if "card_image" in card and card.card_image:
		texture_rect.texture = card.card_image
	vbox.add_child(texture_rect)
	
	# 卡牌名称
	var name_label = Label.new()
	name_label.text = card.cardName if "cardName" in card else "?"
	name_label.add_theme_font_size_override("font_size", 14)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_color_override("font_color", Color(1, 1, 1))
	vbox.add_child(name_label)
	
	# 费用
	var cost_label = Label.new()
	var cost_value = card.cost if "cost" in card else 0
	cost_label.text = "cost: " + str(cost_value)
	cost_label.add_theme_font_size_override("font_size", 12)
	cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_label.add_theme_color_override("font_color", Color(0.5, 0.9, 1))
	vbox.add_child(cost_label)
	
	# 显示卡牌描述（调用 get_card_text 方法）
	if card.has_method("get_card_text"):
		var desc_text = card.get_card_text()
		# 移除 [center] 等 BBCode 标签，只保留文字
		desc_text = desc_text.replace("[center]", "").replace("[/center]", "")
		
		var desc_label = Label.new()
		desc_label.text = desc_text
		desc_label.add_theme_font_size_override("font_size", 10)
		desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		desc_label.size = Vector2(140, 50)
		vbox.add_child(desc_label)
	
	button.add_child(vbox)
	
	# 样式
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.25)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.6, 0.6, 0.8)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	
	button.add_theme_stylebox_override("normal", style)
	
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color(0.25, 0.25, 0.35)
	hover_style.border_width_left = 2
	hover_style.border_width_right = 2
	hover_style.border_width_top = 2
	hover_style.border_width_bottom = 2
	hover_style.border_color = Color(1, 1, 0.8)
	hover_style.corner_radius_top_left = 8
	hover_style.corner_radius_top_right = 8
	hover_style.corner_radius_bottom_left = 8
	hover_style.corner_radius_bottom_right = 8
	button.add_theme_stylebox_override("hover", hover_style)
	
	button.pressed.connect(_on_card_selected.bind(card))
	
	return button

func _on_card_selected(card: Resource):
	var card_name = card.cardName if "cardName" in card else "未知"
	print("选择了卡牌: ", card_name)
	add_card_to_deck(card)
	
	if card_reward_panel:
		card_reward_panel.queue_free()
		card_reward_panel = null
	
	create_return_button(true)

func add_card_to_deck(card: Resource):
	var deck_path = "res://characters/mage/mage_starting_deck.tres"
	var deck = load(deck_path)
	
	print("=== 添加卡牌到卡组 ===")
	print("添加前卡组大小: ", deck.cards.size())
	
	if deck and deck.has_method("add_card"):
		deck.add_card(card)
		ResourceSaver.save(deck, deck_path)
		var card_name = card.cardName if "cardName" in card else "未知"
		print("卡牌已加入卡组: ", card_name)
		print("添加后卡组大小: ", deck.cards.size())
		
		print("当前卡组所有卡牌:")
		for c in deck.cards:
			print("  - ", c.cardName if "cardName" in c else "未知")
	else:
		print("错误：无法加载卡组文件")
	print("=== 添加完成 ===")

func create_return_button(is_victory: bool = true) -> void:
	if return_button:
		return_button.queue_free()
	
	return_button = Button.new()
	return_button.text = "Victory! Return to Map"
	
	var button_size = Vector2(200, 60)
	return_button.size = button_size
	
	var viewport_size = get_viewport_rect().size
	return_button.position = Vector2(
		viewport_size.x / 2 - button_size.x / 2,
		viewport_size.y * 0.3 - button_size.y / 2
	)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.8, 0.2)
	style.bg_color.a = 0.9
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	
	return_button.add_theme_stylebox_override("normal", style)
	return_button.add_theme_color_override("font_color", Color(1, 1, 1))
	return_button.pressed.connect(_on_return_pressed)
	add_child(return_button)

func _on_return_pressed() -> void:
	if player and player.stats:
		current_health = player.stats.health
		print("返回时血量: ", current_health)
	
	# 只保存血量到 mage.tres，不保存卡牌
	var mage = load("res://characters/mage/mage.tres")
	if mage:
		mage.health = current_health
		ResourceSaver.save(mage, "res://characters/mage/mage.tres")
		print("保存血量: ", mage.health, "/", mage.max_health)
	
	battle_finished.emit(self)
