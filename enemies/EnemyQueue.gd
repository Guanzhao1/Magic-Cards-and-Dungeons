extends Node

var enemies: Array = []

func reset_enemies():
	enemies.clear()

	# --- 固定 ---
	var e1 = load("res://enemies/Green Slime/green_slime_enemy.tres")

	# --- 第2-3个（随机顺序）---
	var group1 = [
		load("res://enemies/Goblin/goblin_enemy.tres"),
		load("res://enemies/Skull/skull_enemy.tres")
	]
	group1.shuffle()

	# --- 固定 ---
	var e4 = load("res://enemies/Devil/devil_enemy.tres")

	# --- 第5-7个（随机顺序）---
	var group2 = [
		load("res://enemies/Stone/stone_enemy.tres"),
		load("res://enemies/Plant/plant_enemy.tres"),
		load("res://enemies/Slime/slime_enemy.tres")
	]
	group2.shuffle()

	# --- 合并 ---
	enemies.append(e1)
	enemies.append_array(group1)
	enemies.append(e4)
	enemies.append_array(group2)
	
func boss_fight():
	enemies.clear()
	enemies.append(load("res://enemies/Dragon/dragon_enemy.tres"))

func get_next_enemy():
	if enemies.is_empty():
		return null
	
	return enemies.pop_front() # 关键：取第一个并删除
	
func skip_enemy() -> void:
	if enemies.size() > 0:
		enemies.pop_front()
		
func replace_first_enemy_with_slime():
	if enemies.size() == 0:
		return

	var slime = preload("res://enemies/Green Slime/green_slime_enemy.tres") # 改成你的史莱姆路径
	enemies[0] = slime
