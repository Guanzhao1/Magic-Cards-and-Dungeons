extends Control
signal event_finished(event_node)

func _ready():
	# 自动连接场景内按钮（加入组 EventExit）
	for b in get_tree().get_nodes_in_group("EventExit"):
		if b is Button:
			b.pressed.connect(Callable(self, "_on_exit_pressed"))

func _on_exit_pressed():
	# ⚡把自身作为参数发出信号
	emit_signal("event_finished", self)
