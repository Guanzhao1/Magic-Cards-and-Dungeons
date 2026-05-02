extends Card

@export var block_amount: int = 3


func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var block_effect := BlockEffect.new()
	block_effect.amount = block_amount
	block_effect.execute(targets)

func get_card_text() -> String:
		return "[center]Gain %d block[/center]" % block_amount
