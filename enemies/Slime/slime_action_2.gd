extends EnemyAction

func perform_action() -> void:
	if not enemy or not target:
		return

	var player_mana: int = int(target.stats.mana)
	var enemy_mana: int = max(0, 6 - player_mana)
	
	#数值定义
	
	var damage: int = enemy_mana
	var heal_amount: int = enemy_mana
	if enemy_mana <= 1:
		damage = 0
		heal_amount = 15
	if enemy_mana >= 2:
		damage = 5
		heal_amount = 0
	if enemy_mana >= 4:
		damage = 10
		heal_amount = 0
	
	#攻击相关
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage

	
		# 回血相关
	var heal_effect := HealEffect.new()
	heal_effect.amount = heal_amount
	
	#攻
	var target_array: Array[Node] = [target]
	#护甲/回血
	var self_array: Array[Node] = [enemy]
	
	#动画
	var start_pos: Vector2 = enemy.position
	var tween := create_tween()
	tween.tween_property(enemy, "position", start_pos + Vector2(20, 0), 0.08)
	tween.tween_property(enemy, "position", start_pos - Vector2(20, 0), 0.08)
	tween.tween_property(enemy, "position", start_pos, 0.08)
	
	#效果
	tween.tween_callback(damage_effect.execute.bind(target_array))
	tween.tween_callback(heal_effect.execute.bind(self_array))

	tween.finished.connect(
		func():
			Events.enemy_action_completed.emit(enemy)
	)

func get_intent_data() -> Array:
	return [
		#条件
		[
			{"type": "icon", "icon": enemy.enemy_mana_icon},
			{"type": "text", "text": "<= 1 :"},
			{"type": "text", "text": "15", "color": Color(0.9, 0.9, 0.9)},
			{"type": "icon", "icon": enemy.heal_icon}
		],
				[
			{"type": "icon", "icon": enemy.enemy_mana_icon},
			{"type": "text", "text": ">= 2 :"},
			{"type": "text", "text": "5", "color": Color(0.9, 0.9, 0.9)},
			{"type": "icon", "icon": enemy.damage_icon}
		],
		[
			{"type": "icon", "icon": enemy.enemy_mana_icon},
			{"type": "text", "text": ">= 4 :"},
			{"type": "text", "text": "5", "color": Color(0.9, 0.9, 0.9)},
			{"type": "icon", "icon": enemy.damage_icon}
		],

	]
