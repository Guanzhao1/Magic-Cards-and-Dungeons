class_name CardUI
extends Control

signal reparent_requested(card_ui: CardUI)
@export var card: Card:set = _set_card
@export var char_stats: CharacterStats : set = _set_char_stats


@onready var image: TextureRect = $Image
@onready var cost: Label = $Cost

@onready var card_name: RichTextLabel = $MarginContainer/VBoxContainer/CardName
@onready var card_text: RichTextLabel = $MarginContainer/VBoxContainer/CardText

@onready var drop_point_detector: Area2D = $dropPointDetector
@onready var card_state_machine: CardStateMachine = $CardStateMachine as CardStateMachine
@onready var targets: Array[Node] = []

var playable := true : set = _set_playable
var disabled := false


func _ready() -> void:
	Events.card_drag_started.connect(_on_card_drag_or_aiming_started)
	Events.card_drag_ended.connect(_on_card_drag_or_aim_ended)
	card_state_machine.init(self)


func _input(event: InputEvent) -> void:
	card_state_machine.on_input(event)
	
func play() -> void:
	if not card:
		return
	card.play(char_stats)
	queue_free()


func _on_gui_input(event: InputEvent) -> void:
	card_state_machine.on_gui_input(event)


func _on_mouse_entered() -> void:
	card_state_machine.on_mouse_entered()


func _on_mouse_exited() -> void:
	card_state_machine.on_mouse_exited()

func _set_card(value:Card) -> void:
	if not is_node_ready():
		await ready
	
	card = value
	cost.text = str(card.cost)
	image.texture = card.image
	card_name.text = card.cardName
	card_text.text = card.get_card_text()
	
func _set_playable(value:bool) -> void:
	playable = value
	if not playable: 
		cost.add_theme_color_override("font_color", Color.RED)
	else:
		cost.add_theme_color_override("font_color", Color.BLACK)

func _set_char_stats(value:CharacterStats) -> void:
	char_stats = value
	char_stats.stats_changed.connect(_on_char_stats_changed)

func _on_drop_point_detector_area_entered(area: Area2D) -> void:
	if not targets.has(area):
		targets.append(area)


func _on_drop_point_detector_area_exited(area: Area2D) -> void:
	targets.erase(area)

func _on_card_drag_or_aiming_started(used_card: CardUI) -> void:
	if used_card == self:
		return
	disabled = true
	
func _on_card_drag_or_aim_ended(_card: CardUI) -> void:
	disabled = false
	self.playable = char_stats.can_play_card(card)


func _on_char_stats_changed() -> void:
	self.playable = char_stats.can_play_card(card)
