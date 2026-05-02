extends Card

@export var damage: int = 1
@export var block_amount: int = 1
@export var mana_gain: int = 1
@export var draw_amount: int = 1
@export var heal_amount: int = 1



func apply_effects(targets: Array[Node], char_stats: CharacterStats) -> void:
	#伤害
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage
	damage_effect.execute([targets[1]])
	#防御
	var block_effect := BlockEffect.new()
	block_effect.amount = block_amount
	block_effect.execute([targets[0]])
	#回蓝
	char_stats.mana = clamp(
		char_stats.mana + mana_gain,
		0,
		char_stats.max_mana
	)
	char_stats.stats_changed.emit()
	#摸牌
	Events.draw_cards_requested.emit(draw_amount)
	#回血
	var heal_effect := HealEffect.new()
	heal_effect.amount = heal_amount
	heal_effect.execute([targets[0]])

func get_card_text() -> String:
	return "[center]Deal %d damage \n Gain %d block \n Draw %d card \n Gain %d mana[/center]" % [damage, block_amount,draw_amount,mana_gain]
	
