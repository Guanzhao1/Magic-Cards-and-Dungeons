extends Card

@export var damage1: int = 5
@export var damage2: int = 15
@export var damage3: int = 115

func apply_effects(targets: Array[Node], _char_stats: CharacterStats) -> void:
	var roll := randf() # 0~1

	var damage_effect := DamageEffect.new()
	if roll < 0.66:
		damage_effect.amount = damage1
	elif roll < 0.99:
		damage_effect.amount = damage2
	else:
		damage_effect.amount = damage3
	damage_effect.execute(targets)


func get_card_text() -> String:
	return "[center]66%% deal %d damage \n 33%% deal %d damage \n 1%% deal %d damage[/center]" % [damage1,damage2,damage3]
