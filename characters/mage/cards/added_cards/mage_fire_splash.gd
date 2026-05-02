extends Card
@export var damage: int = 5


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	targets[0].set_block(0)
	
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage
	damage_effect.execute(targets)

func get_card_text() -> String:
	return "[center]Remove enemy's block\n desl %d damage[/center]" % damage
