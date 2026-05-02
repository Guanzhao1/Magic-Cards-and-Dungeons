extends Control

@onready var menu_btn = $MenuButton
@onready var exit_btn = $ExitButton

func _ready():
	# 确保全屏
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2.ZERO
	
	# 安全检查
	if menu_btn == null:
		print("错误：找不到 MenuButton！")
		return
	
	if exit_btn == null:
		print("错误：找不到 ExitButton！")
		return
	
	# 连接信号
	menu_btn.pressed.connect(_on_menu_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)
	
	print("GameOver 界面已启动")

func _on_menu_pressed():
	print("返回主菜单")
	# 先断开所有连接，防止错误
	if menu_btn:
		menu_btn.pressed.disconnect(_on_menu_pressed)
	if exit_btn:
		exit_btn.pressed.disconnect(_on_exit_pressed)
	
	var scene_path = "res://scenes/StartScreen/start_screen.tscn"
	
	if ResourceLoader.exists(scene_path):
		# 使用 call_deferred 延迟切换
		call_deferred("_change_scene", scene_path)
	else:
		print("场景文件不存在: ", scene_path)

func _on_exit_pressed():
	print("退出游戏")
	get_tree().quit()

func _change_scene(path: String):
	get_tree().change_scene_to_file(path)
