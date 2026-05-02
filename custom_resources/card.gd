class_name Card
extends Resource

enum Type{ATTACK, SKILL, POWER}
enum Target{SELF,ENEMIES,EVERYONE}

@export_group("Card Attributes")
@export var id:String
@export var type:Type
@export var target:Target
@export var cost: int

@export_group("Card Visuals")
@export var image: Texture
@export var card_image: Texture
@export_multiline var cardName: String
@export_multiline var cardText: String = ""

func get_card_text() -> String:
	return cardText

func _get_targets() -> Array[Node]:
	var tree := Engine.get_main_loop() as SceneTree

	match target:
		Target.SELF:
			return tree.get_nodes_in_group("player")

		Target.ENEMIES:
			return tree.get_nodes_in_group("enemies")

		Target.EVERYONE:
			return tree.get_nodes_in_group("player") + tree.get_nodes_in_group("enemies")

		_:
			return []


func play(char_stats: CharacterStats) -> void:
	Events.card_played.emit(self)
	char_stats.mana -= cost
	apply_effects(_get_targets(), char_stats)


func apply_effects(_targets: Array[Node], _char_stats: CharacterStats) -> void:
	pass
