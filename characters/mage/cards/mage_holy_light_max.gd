extends Card

@export var heal_amount: int = 5
@export var draw_amount: int = 1
@export var block_amount: int = 3

func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var heal_effect := HealEffect.new()
	heal_effect.amount = heal_amount
	heal_effect.execute(targets)
	
	var block_effect := BlockEffect.new()
	block_effect.amount = block_amount
	block_effect.execute(targets)
	
	Events.draw_cards_requested.emit(1)


func get_card_text() -> String:
	return "[center]Heal %d HP\nGain %d Block draw %d card[/center]" % [heal_amount, block_amount, draw_amount]
