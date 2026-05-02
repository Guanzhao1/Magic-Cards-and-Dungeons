extends Card

@export var damage: int = 0


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage+_char_stats.get_block()
	damage_effect.execute(targets)

func get_card_text() -> String:
	return "[center]Deal damage equal to your block[/center]" 
