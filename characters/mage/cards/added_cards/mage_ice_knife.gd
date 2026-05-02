extends Card

@export var damage: int = 8
@export var draw_amount: int = 1


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = damage
	damage_effect.execute(targets)
	Events.draw_cards_requested.emit(1)

func get_card_text() -> String:
	return "[center]Deal %d damage[/center]\n Draw %d card[/center]" % [damage, draw_amount]
