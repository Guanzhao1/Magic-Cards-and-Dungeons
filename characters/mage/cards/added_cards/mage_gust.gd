extends Card

@export var damage: int = 1
@export var block_amount: int = 1
@export var repeatLow: int = 2
@export var repeatHigh: int = 5



func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var times := randi_range(repeatLow, repeatHigh)
	print(times)
	var block_effect := BlockEffect.new()
	var damage_effect := DamageEffect.new()
	damage_effect.amount = times
	damage_effect.execute([targets[1]])
	block_effect.amount = times
	block_effect.execute([targets[0]])
		


func get_card_text() -> String:
	return "[center]Deal %d-%d damage \ngain equal amount of block[/center]" % [repeatLow,repeatHigh]
