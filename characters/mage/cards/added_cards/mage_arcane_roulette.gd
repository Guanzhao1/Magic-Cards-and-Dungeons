extends Card

@export var damage: int = 10
@export var block_amount: int = 6
@export var mana_gain: int = 4


func apply_effects(targets: Array[Node], char_stats: CharacterStats) -> void:
	var roll := randi_range(1, 3)

	if roll == 1:
		# 获得6防御
		var block_effect := BlockEffect.new()
		block_effect.amount = block_amount
		block_effect.execute([targets[0]])

	elif roll == 2:
		# 获得4 mana
		char_stats.mana = clamp(
			char_stats.mana + mana_gain,
			0,
			char_stats.max_mana
		)
		char_stats.stats_changed.emit()

	else:
		# 造成10伤害
		var damage_effect := DamageEffect.new()
		damage_effect.amount = damage
		damage_effect.execute([targets[1]])


func get_card_text() -> String:
	return "[center]Randomly:\nGain %d block\nor Gain %d mana\nor Deal %d damage[/center]" % [block_amount, mana_gain, damage]
