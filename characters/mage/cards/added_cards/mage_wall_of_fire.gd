extends Card

@export var damage: int = 4
@export var block_amount: int = 2
@export var draw_amount: int = 1


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage
	damage_effect.execute([targets[1]])
	var block_effect := BlockEffect.new()
	block_effect.amount = block_amount
	block_effect.execute([targets[0]])
	Events.draw_cards_requested.emit(1)
	

func get_card_text() -> String:
	return "[center]Deal %d damage \n Gain %d block \n Draw %d card[/center]" % [damage, block_amount,draw_amount]
