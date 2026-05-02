extends Card

@export var draw_amount: int = 2
@export var heal_amount: int = 3



func apply_effects(targets: Array[Node], char_stats: CharacterStats) -> void:

	char_stats.stats_changed.emit()
	#摸牌
	Events.draw_cards_requested.emit(draw_amount)
	#回血
	var heal_effect := HealEffect.new()
	heal_effect.amount = heal_amount
	heal_effect.execute(targets)

func get_card_text() -> String:
	return "[center] Draw %d card \n Heal %d HP[/center]" % [draw_amount,heal_amount]
	
