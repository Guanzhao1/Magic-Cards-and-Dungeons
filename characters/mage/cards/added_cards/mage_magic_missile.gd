extends Card

@export var damage: int = 2
@export var times: int = 3

func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	for i in range(times):
		var damage_effect := DamageEffect.new()
		damage_effect.amount = damage
		damage_effect.execute(targets)

func get_card_text() -> String:
	return "[center]Deal %d damage %d times[/center]" % [damage, times]
