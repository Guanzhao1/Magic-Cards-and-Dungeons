# Map.gd
extends Node2D

var camera: Camera2D
var current_node = 0

# 新增：货币相关
var money: int = 2
var money_display: Label

# 新增：血量相关
var player_health = 30

# 是否正在事件中
var event_active = false

# 四个事件
var event_scenes = [
	preload("res://scenes/Event/Bad.tscn"),
	preload("res://scenes/Event/Diecfight.tscn"),
	preload("res://scenes/Event/Good.tscn"),
	preload("res://scenes/Event/Sacrifice.tscn")
]

# 地图行列规则
var column_count = 8
var row_count = 3
var column_width = 250
var row_height = 180

# 地图边距
var map_margin_left = 150
var map_margin_top = 150

var nodes = []
var positions = []

# 地图层，用来放节点和连线
var map_layer: Node2D
# 事件层 - 使用CanvasLayer替代Control
var event_layer: CanvasLayer
# 背景层
var background_layer: CanvasLayer

# 角色小人
var player_icon: Sprite2D

func _ready():
	randomize()
	setup_camera()
	add_background()
	
	# 地图层
	map_layer = Node2D.new()
	map_layer.name = "MapLayer"
	add_child(map_layer)

	# 事件层 - CanvasLayer会始终在屏幕正确位置
	event_layer = CanvasLayer.new()
	event_layer.name = "EventLayer"
	event_layer.layer = 1  # 确保在顶层
	add_child(event_layer)

	generate_map()
	generate_positions()
	draw_map()
	
	#小人相关
	spawn_player_icon()
	

	# 等待一帧确保viewport大小正确
	await get_tree().process_frame
	update_camera()
	
	add_money_display()

# --------------------------
#小人创建函数
func spawn_player_icon():
	# 如果旧的小人还在，先删掉
	if player_icon and is_instance_valid(player_icon):
		player_icon.queue_free()
		
	var player_offset := Vector2(0, -50)
	
	player_icon = Sprite2D.new()
	player_icon.texture = load("res://assets/mage/mage_image.png") # 换成你的图片路径
	player_icon.scale = Vector2(0.1, 0.1)
	player_icon.z_index = 100
	player_icon.position = positions[current_node] + player_offset
	

	map_layer.add_child(player_icon)

func setup_camera():
	camera = get_node_or_null("Camera2D")
	if camera == null:
		camera = Camera2D.new()
		camera.name = "Camera2D"
		camera.enabled = true
		camera.anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
		# 添加平滑移动
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 5.0
		add_child(camera)

# --------------------------
func add_background():
	background_layer = CanvasLayer.new()
	background_layer.name = "BackgroundLayer"
	background_layer.layer = -1
	add_child(background_layer)
	
	var bg = TextureRect.new()
	bg.name = "Background"
	bg.texture = load("res://scenes/Map/unnamed.jpg")
	
	# 拉伸填满整个屏幕
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	
	background_layer.add_child(bg)

# --------------------------
func generate_map():
	nodes.clear()
	nodes.append({"type":"Start","column":0,"row":1,"connections":[]})
	var previous_column_nodes = [0]

	for col in range(1,column_count):
		var new_column_nodes = []
		var node_count = randi_range(3,row_count)
		for r in range(node_count):
			var index = nodes.size()
			nodes.append({"type":"Fight","column":col,"row":r,"connections":[]})
			new_column_nodes.append(index)
		for prev in previous_column_nodes:
			if nodes[prev]["type"] == "Start" and col == 1:
				for idx in new_column_nodes:
					nodes[prev]["connections"].append(idx)
			else:
				var prev_row = nodes[prev]["row"]
				new_column_nodes.sort_custom(func(a,b):
					return abs(nodes[a]["row"] - prev_row) < abs(nodes[b]["row"] - prev_row)
			)
			var connect_count = min(2, new_column_nodes.size())
			for i in range(connect_count):
				nodes[prev]["connections"].append(new_column_nodes[i])

		previous_column_nodes = new_column_nodes

	var boss_index = nodes.size()
	nodes.append({"type":"Boss","column":column_count,"row":1,"connections":[]})
	for prev in previous_column_nodes:
		nodes[prev]["connections"].append(boss_index)
	assign_node_types()

# --------------------------
func generate_positions():
	positions.clear()
	for n in nodes:
		var x = map_margin_left + n["column"] * column_width
		var y = map_margin_top + n["row"] * row_height
		positions.append(Vector2(x,y))

# --------------------------
func draw_map():
	# 清理 map_layer
	for child in map_layer.get_children():
		child.queue_free()
	draw_connections()
	draw_nodes()
	update_camera()
	spawn_player_icon()

# --------------------------
func draw_connections():
	for i in range(nodes.size()):
		for target in nodes[i]["connections"]:
			var line = Line2D.new()
			line.width = 3
			line.add_point(positions[i])
			line.add_point(positions[target])
			map_layer.add_child(line)

# --------------------------
func draw_nodes():
	for i in range(nodes.size()):
		var ntype = nodes[i]["type"]
		var pos = positions[i]
		var btn = null
		match ntype:
			"Start":
				btn = create_button(pos, ntype, Color(0.3,1,0.3), Vector2(120,60))
			"Boss":
				btn = create_button(pos, ntype, Color(1,0.3,0.3), Vector2(120,60))
			"Fight":
				btn = create_button(pos, ntype, Color(1,1,1))
			"Event":
				btn = create_circle(pos, ntype, Color(1,1,0.3))
			"Shop":
				btn = create_diamond(pos, ntype, Color(0.3,0.5,1))

		if event_active:
			btn.disabled = true
		elif i == current_node:
			btn.modulate = Color(0.4,1,0.4)
		elif not i in nodes[current_node]["connections"]:
			btn.disabled = true

		btn.pressed.connect(_on_node_pressed.bind(i))
		map_layer.add_child(btn)

# --------------------------
func create_button(pos,text,color,size=Vector2(100,50)):
	var btn = Button.new()
	btn.text = text
	btn.position = pos - size/2
	btn.size = size
	btn.add_theme_color_override("font_color", Color(0,0,0))
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.bg_color.a = 0.8
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)
	btn.add_theme_stylebox_override("pressed", style)
	return btn

func create_circle(pos,text,color,radius=35):
	var btn = Button.new()
	btn.text = text
	btn.position = pos - Vector2(radius,radius)
	btn.size = Vector2(radius*2,radius*2)
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	btn.add_theme_stylebox_override("normal", style)
	return btn

func create_diamond(pos,text,color,size=60):
	var btn = Button.new()
	btn.text = text
	btn.position = pos - Vector2(size/2,size/2)
	btn.size = Vector2(size,size)
	var poly = Polygon2D.new()
	poly.color = color
	poly.polygon = [Vector2(0,-size/2),Vector2(size/2,0),Vector2(0,size/2),Vector2(-size/2,0)]
	poly.position = Vector2(size/2,size/2)
	btn.add_child(poly)
	return btn

# --------------------------
func _on_node_pressed(index):
	if event_active:
		return
	if index in nodes[current_node]["connections"]:
		current_node = index
		var type = nodes[index]["type"]
		print("进入:", type)
		if type == "Event":
			enter_random_event()
		elif type == "Fight":
			enter_battle(false)
		elif type == "Shop":
			enter_shop()
		elif type == "Boss":
			EnemyQueue.boss_fight()
			enter_battle(true)
		else:
			draw_map()
			

# --------------------------
func update_camera():
	if camera:
		var viewport_size = get_viewport_rect().size
		
		# 设置缩放让地图显示合适大小
		# 你可以调整这个值来控制地图的显示大小
		camera.zoom = Vector2(0.8, 0.8)
		
		# 计算地图的Y轴中心点
		var map_center_y = map_margin_top + (row_count * row_height) / 2
		
		# 获取当前节点的X位置
		var target_x = positions[current_node].x
		
		# 计算视野宽度
		var visible_width = viewport_size.x / camera.zoom.x
		var half_width = visible_width / 2
		
		# 计算地图的X轴范围
		var map_min_x = map_margin_left
		var map_max_x = map_margin_left + column_count * column_width
		
		# 限制摄像机X位置，确保不会看到地图外的空白
		var min_camera_x = map_min_x + half_width - 100
		var max_camera_x = map_max_x - half_width + 100
		
		# 如果地图宽度小于视野宽度，则居中显示
		if map_max_x - map_min_x < visible_width:
			camera.position.x = (map_min_x + map_max_x) / 2
		else:
			camera.position.x = clamp(target_x, min_camera_x, max_camera_x)
		
		# Y轴始终居中显示
		camera.position.y = map_center_y
		
		# 更新背景层的位置以跟随摄像机
		if background_layer:
			# CanvasLayer默认不受摄像机影响，所以不需要移动
			pass

# --------------------------
func enter_random_event():
	event_active = true
	EnemyQueue.skip_enemy()
	var scene = event_scenes.pick_random()
	#var scene = event_scenes[2] #测试用
	var event_instance = scene.instantiate()
	
	# 添加到CanvasLayer - 这样会自动在屏幕正确位置
	event_layer.add_child(event_instance)

	# 设置事件为全屏
	if event_instance is Control:
		event_instance.set_anchors_preset(Control.PRESET_FULL_RECT)
		event_instance.size = Vector2.ZERO

	# 隐藏地图节点和连线
	map_layer.visible = false
	
	# 背景层保持可见（因为是CanvasLayer，会自动显示）

	# 连接事件结束信号
	if event_instance.has_signal("event_finished"):
		event_instance.connect("event_finished", Callable(self, "_on_event_finished"))

# --------------------------
func enter_battle(is_boss: bool = false):
	event_active = true
	
	var battle_scene = preload("res://scenes/Battle/battle.tscn")
	var battle_instance = battle_scene.instantiate()
	
	# 传递血量
	battle_instance.set_health(player_health)
	
	if battle_instance.has_method("set_boss_battle"):
		battle_instance.set_boss_battle(is_boss)
	
	event_layer.add_child(battle_instance)
	
	if battle_instance is Control:
		battle_instance.set_anchors_preset(Control.PRESET_FULL_RECT)
		battle_instance.size = Vector2.ZERO
	
	map_layer.visible = false
	
	# 只需要连接信号，不需要创建返回按钮
	battle_instance.connect("battle_finished", Callable(self, "_on_battle_finished"))

func _on_battle_finished(battle_node):
	# 获取战斗后的血量
	if battle_node.has_method("get_health"):
		player_health = battle_node.get_health()
		print("剩余血量: ", player_health)
		
	battle_node.queue_free()
	event_active = false
	map_layer.visible = true
	draw_map()
	
# --------------------------
func enter_shop():
	"""进入商店"""
	event_active = true
	EnemyQueue.skip_enemy()
	
	var shop_scene = preload("res://scenes/Shop/Shop.tscn")
	var shop_instance = shop_scene.instantiate()
	
	event_layer.add_child(shop_instance)
	
	if shop_instance is Control:
		shop_instance.set_anchors_preset(Control.PRESET_FULL_RECT)
		shop_instance.size = Vector2.ZERO
	
	map_layer.visible = false
	
	if shop_instance.has_signal("shop_closed"):
		shop_instance.connect("shop_closed", Callable(self, "_on_shop_closed"))

func _on_shop_closed():
	"""商店关闭"""
	event_active = false
	map_layer.visible = true
	
	# 只刷新节点按钮，不清除连线，不改变 current_node
	refresh_map_nodes()
	
func refresh_map_nodes():
	"""刷新地图节点按钮（保持 current_node 不变）"""
	# 只删除按钮节点，保留连线
	for child in map_layer.get_children():
		if child is Button:
			child.queue_free()
	
	# 重新绘制节点
	draw_nodes()
	spawn_player_icon()
	
# --------------------------
func _on_event_finished(event_node):
	if event_node:
		event_node.queue_free()
	event_active = false

	# 恢复地图层显示
	map_layer.visible = true

	draw_map()

	
func assign_node_types():
	# 先把除 Start/Boss 外全部重置为 Fight（保证可重复生成时稳定）
	for i in range(nodes.size()):
		if nodes[i]["type"] != "Start" and nodes[i]["type"] != "Boss":
			nodes[i]["type"] = "Fight"

	# 收集普通节点 index（排除 Start/Boss）
	var normal_indices: Array[int] = []
	for i in range(nodes.size()):
		if nodes[i]["type"] == "Fight": # 现在普通节点都已是 Fight
			normal_indices.append(i)

	# Shop 必须在第4列之后（column >= 4）
	var shop_candidates: Array[int] = []
	for i in normal_indices:
		if nodes[i]["column"] >= 4:
			shop_candidates.append(i)

	shop_candidates.shuffle()
	normal_indices.shuffle()

	# 随机数量：Shop 1~2，Event 2~3
	var shop_count = randi_range(2, 3)
	var event_count = randi_range(3, 4)

	# 如果 Shop 候选不足，就只能放到现有候选数量（不满足就放不满）
	shop_count = min(shop_count, shop_candidates.size())

	# 先挑 Shop
	var used: Dictionary = {}
	for k in range(shop_count):
		var idx = shop_candidates[k]
		nodes[idx]["type"] = "Shop"
		used[idx] = true

	# 再挑 Event（从非 Shop 的普通节点里挑）
	var event_candidates: Array[int] = []
	for i in normal_indices:
		if not used.has(i):
			event_candidates.append(i)

	event_candidates.shuffle()
	event_count = min(event_count, event_candidates.size())

	for k in range(event_count):
		var idx = event_candidates[k]
		nodes[idx]["type"] = "Event"
		used[idx] = true

# 添加这两个新函数
func add_money_display():
	var canvas = CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)
	
	money_display = Label.new()
	money_display.text = "💰 2"
	money_display.add_theme_font_size_override("font_size", 32)
	money_display.add_theme_color_override("font_color", Color(1, 1, 0))
	
	# 等待一帧确保视口大小正确
	await get_tree().process_frame
	var viewport_size = get_viewport_rect().size
	money_display.position = Vector2(viewport_size.x - 150, 20)
	money_display.size = Vector2(140, 50)
	
	canvas.add_child(money_display)

func add_money(amount: int):
	money += amount
	money_display.text = "💰 " + str(money)
	print("获得 ", amount, " 金币！当前金币: ", money)
	
func get_money() -> int:
	"""获取玩家金钱"""
	return money
