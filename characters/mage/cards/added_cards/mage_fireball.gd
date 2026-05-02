extends Card

@export var damage: int = 13


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage
	damage_effect.execute(targets)
	
func get_card_text() -> String:
	return "[center]Deal %d damage[/center]" % damage
