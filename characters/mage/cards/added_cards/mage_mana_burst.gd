extends Card

@export var damage: int = 1


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage*(6-_char_stats.mana)
	damage_effect.execute(targets)

func get_card_text() -> String:
	return "[center]Deal %d damage for each enemy's mana[/center]" % damage
