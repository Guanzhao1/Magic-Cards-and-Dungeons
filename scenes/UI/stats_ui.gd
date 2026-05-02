class_name StatsUI
extends HBoxContainer

#@onready var blockImage: HBoxContainer = $
@onready var block: Label = %Block
@onready var block_label: Label = %BlockLabel
#@onready var healthImage: HBoxContainer = $
@onready var health: Label = %Health
@onready var health_label: Label = %HealthLabel
@onready var healthS_label: Label = %Health_
@onready var healthMax_label: Label = %HealthMax


func update_stats(stats: Stats) -> void:
	block_label.text = str(stats.block)
	health_label.text = str(stats.health)
	healthMax_label.text = str(stats.max_health)

	block.visible = stats.block > 0
	block_label.visible = stats.block > 0
	health.visible = stats.health > 0
