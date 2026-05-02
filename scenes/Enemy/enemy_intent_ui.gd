class_name EnemyIntentUI
extends Node2D

var hover_timer: Timer
var tooltip_layer: CanvasLayer
var tooltip_box: PanelContainer = null
var current_tooltip_text: String = ""


func _ready() -> void:
	hover_timer = Timer.new()
	hover_timer.wait_time = 0.5
	hover_timer.one_shot = true
	hover_timer.timeout.connect(_show_tooltip)
	add_child(hover_timer)

	tooltip_layer = CanvasLayer.new()
	tooltip_layer.layer = 999
	get_tree().root.add_child.call_deferred(tooltip_layer)


func _exit_tree() -> void:
	hide_tooltip()

	if tooltip_layer and is_instance_valid(tooltip_layer):
		tooltip_layer.queue_free()


func _process(_delta: float) -> void:
	if tooltip_box and is_instance_valid(tooltip_box):
		tooltip_box.position = get_viewport().get_mouse_position() + Vector2(-300, -80)


func create_intent_box() -> PanelContainer:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(120, 60)

	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_entered.connect(_on_intent_mouse_entered)
	panel.mouse_exited.connect(_on_intent_mouse_exited)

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
	panel.add_theme_stylebox_override("panel", style)

	var margin = MarginContainer.new()
	margin.name = "MarginContainer"
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.name = "Lines"
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	return panel


func create_panel_and_get_vbox() -> VBoxContainer:
	for child in get_children():
		if child != hover_timer:
			child.queue_free()

	var panel = create_intent_box()
	add_child(panel)

	var vbox := panel.get_node("MarginContainer/Lines") as VBoxContainer
	return vbox


func create_line() -> HBoxContainer:
	var line = HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	return line


func add_text(line: HBoxContainer, text: String, color: Color = Color.WHITE) -> void:
	var label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 30)
	label.add_theme_color_override("font_color", color)
	line.add_child(label)


func add_icon(line: HBoxContainer, icon_texture: Texture2D) -> void:
	var texture_rect = TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.custom_minimum_size = Vector2(50, 50)
	texture_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(texture_rect)


func show_intent(intent_lines: Array, tooltip_text: String = "") -> void:
	current_tooltip_text = tooltip_text

	var vbox := create_panel_and_get_vbox()
	if not vbox:
		print("vbox not found")
		return

	for line_data in intent_lines:
		var line := create_line()

		for part in line_data:
			if not part is Dictionary:
				continue

			var part_type = part.get("type", "")

			if part_type == "text":
				var text_value: String = str(part.get("text", ""))
				var text_color: Color = part.get("color", Color.WHITE)
				add_text(line, text_value, text_color)

			elif part_type == "icon":
				var icon_texture: Texture2D = part.get("icon", null)
				if icon_texture:
					add_icon(line, icon_texture)

		vbox.add_child(line)

func _on_intent_mouse_entered() -> void:
	current_tooltip_text = "Enemy Intent:\nShows what the enemy will do this turn.\n\nEnemy mana = 6 - your current mana.(Represented by red mana.)\n\"Each Mana\" means the effect repeats once per enemy mana. Lower mana makes enemies stronger.\n\n\">=\" and \"<=\" define ranges based on enemy mana. If the value fits the condition, that effect triggers. \nIf multiple conditions match, all of them will trigger."
	hover_timer.start()


func _on_intent_mouse_exited() -> void:
	hover_timer.stop()
	hide_tooltip()


func _show_tooltip() -> void:
	hide_tooltip()

	if not tooltip_layer or not is_instance_valid(tooltip_layer):
		return

	tooltip_box = PanelContainer.new()
	tooltip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.08, 0.95)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.8, 0.8, 1)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	tooltip_box.add_theme_stylebox_override("panel", style)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	tooltip_box.add_child(margin)

	var label = Label.new()
	label.text = current_tooltip_text
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size = Vector2(260, 0)
	margin.add_child(label)

	tooltip_layer.add_child(tooltip_box)
	tooltip_box.position = get_viewport().get_mouse_position() + Vector2(-300,-80)


func hide_tooltip() -> void:
	if tooltip_box and is_instance_valid(tooltip_box):
		tooltip_box.queue_free()
	tooltip_box = null
