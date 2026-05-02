class_name EnemyStats
extends Stats

@export var ai: PackedScene
@export var visual_scale: float = 1.0


func create_instance() -> EnemyStats:
	var instance := duplicate() as EnemyStats
	instance.health = max_health
	instance.block = 0
	return instance
