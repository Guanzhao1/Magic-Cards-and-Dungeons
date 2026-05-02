extends EnemyAction

func perform_action() -> void:
	if not enemy or not target:
		return

	var player_mana: int = target.stats.mana
	var enemy_mana: int = max(0, 6 - player_mana)
	var damage: int
	
	if enemy_mana <= 3:
		damage = 3
	if enemy_mana >= 4:
		damage = 5

	var start_pos := enemy.position
	var offset := Vector2(20, 0)

	var damage_effect := DamageEffect.new()
	var target_array: Array[Node] = [target]
	damage_effect.amount = damage

	var tween := create_tween()
	tween.tween_property(enemy, "position", start_pos + offset, 0.08)
	tween.tween_property(enemy, "position", start_pos - offset, 0.08)
	tween.tween_property(enemy, "position", start_pos, 0.08)
	tween.tween_callback(damage_effect.execute.bind(target_array))

	tween.finished.connect(
		func():
			Events.enemy_action_completed.emit(enemy)
	)

func get_intent_data() -> Array:
	return [
		[
			{"type": "icon", "icon": enemy.enemy_mana_icon},
			{"type": "text", "text": "<= 3 :"},
			{"type": "text", "text": "3", "color": Color(0.9, 0.9, 0.9)},
			{"type": "icon", "icon": enemy.damage_icon}
		],
		[
			{"type": "icon", "icon": enemy.enemy_mana_icon},
			{"type": "text", "text": ">= 4 :"},
			{"type": "text", "text": "5", "color": Color(0.9, 0.9, 0.9)},
			{"type": "icon", "icon": enemy.damage_icon}
		]
	]
