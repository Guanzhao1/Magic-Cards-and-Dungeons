extends Card

@export var mana_gain: int = 1


func apply_effects(_targets: Array[Node], char_stats: CharacterStats) -> void:
	char_stats.mana = clamp(
		char_stats.mana + mana_gain,
		0,
		char_stats.max_mana
	)

	char_stats.stats_changed.emit()
	
func get_card_text() -> String:
	return "[center]Gain %d mana[/center]" % mana_gain
