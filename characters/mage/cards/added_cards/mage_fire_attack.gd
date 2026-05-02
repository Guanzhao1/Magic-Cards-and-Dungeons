extends Card

@export var damage: int = 5
@export var mana_gain: int = 2


func apply_effects(targets: Array[Node], char_stats: CharacterStats) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage
	damage_effect.execute(targets)
	if char_stats.mana <= 1:
		char_stats.mana = clamp(
		char_stats.mana + mana_gain,
		0,
		char_stats.max_mana
		)

		char_stats.stats_changed.emit()
		

func get_card_text() -> String:
	return "[center]Deal %d damage\nIf you have no Mana:\nGain %d Mana.[/center]" % [damage,mana_gain]
