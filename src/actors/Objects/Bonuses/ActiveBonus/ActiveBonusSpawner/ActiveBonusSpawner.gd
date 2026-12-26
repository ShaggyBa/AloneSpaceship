extends Node2D

var preloadedBonuses = [
		preload("res://src/actors/Objects/Bonuses/ActiveBonus/BonusShield/ShieldBonus.tscn"),
		preload("res://src/actors/Objects/Bonuses/ActiveBonus/BonusHealth/HealthBonus.tscn"),
		preload("res://src/actors/Objects/Bonuses/ActiveBonus/BonusDamage/DamageBonus.tscn"),
	]

@export var nextSpawnTime: float = 3.0

@onready var spawnTimer = $SpawnTimer

func _ready():
	randomize()
	spawnTimer.start(nextSpawnTime)

func _on_SpawnTimer_timeout():
	var bonusPreloaded = preloadedBonuses[randi() % preloadedBonuses.size()]
	var bonus = bonusPreloaded.instantiate()
	
	# Position 
	bonus.position = Vector2(ViewportLayout.get_spawn_x(58.0), ViewportLayout.get_random_spawn_y(30.0))
	SpawnService.spawn(bonus, get_parent())

	spawnTimer.set_wait_time(randf_range(nextSpawnTime / 2, nextSpawnTime * 2))
	spawnTimer.start()
