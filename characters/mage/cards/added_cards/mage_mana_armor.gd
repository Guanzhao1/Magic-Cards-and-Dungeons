extends Card

@export var block_amount: int = 7




func apply_effects(targets: Array[Node], char_stats: CharacterStats) -> void:

	#防御
	var block_effect := BlockEffect.new()
	block_effect.amount = block_amount
	block_effect.execute(targets)
	

func get_card_text() -> String:
	return "[center]Gain %d block [/center]" % block_amount
	
