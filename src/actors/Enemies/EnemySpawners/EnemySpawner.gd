extends Node2D

@export var nextSpawnTime: float = 5.0
@export var minSpawnRate: float = 1.0
@export var maxEnemySpawn: int = 5
@export var changeSpawnRate: bool = false 


var enemies = []
var preloadedEnemies = [
	preload("res://src/actors/Enemies/FastEnemy/FastEnemy.tscn"),
	preload("res://src/actors/Enemies/ShooterEnemy/ShooterEnemy.tscn")
]

@onready var battleEnemy = preload("res://src/actors/Enemies/BattleEnemy/BattleEnemy.tscn")

@onready var counter = 1

@onready var spawnTimer = $SpawnTimer
@onready var pos = $Marker2D

@onready var difficultCoef = 1.0

@onready var viewportRect = get_viewport_rect()

func _ready():
	randomize()

	spawnTimer.start(nextSpawnTime)
	
func _on_SpawnTimer_timeout():
	var currentScore = RunState.score
	
	if get_tree().get_nodes_in_group("enemy").size() < maxEnemySpawn:
		
		# Создание врага
		var preloadedEnemy = preloadedEnemies[randi() % preloadedEnemies.size()]
		var enemy = preloadedEnemy.instantiate()
		var spawned := false

		if preloadedEnemy == preloadedEnemies[0]:
			createFastEnemy(enemy)
			spawned = true
		elif preloadedEnemy == preloadedEnemies[1]:
			createShooterEnemy(enemy)
			spawned = true

		if currentScore > 10000 and not battleEnemy in preloadedEnemies:
			preloadedEnemies.append(battleEnemy)

		if preloadedEnemy == battleEnemy \
		and get_tree().get_nodes_in_group("BattleEnemy").size() < maxEnemySpawn / counter:
			createBattleEnemy(enemy)
			spawned = true

		if not spawned:
			enemy.queue_free()
			
		if changeSpawnRate:
			if nextSpawnTime > minSpawnRate:
				nextSpawnTime -= 0.05 
				
		increaseMaxEnemySpawn(currentScore)
				
		# Рестарт таймера
		spawnTimer.start(nextSpawnTime)
	else:
		spawnTimer.start(nextSpawnTime)
		
		
func increaseMaxEnemySpawn(score):
	if score / 2500.0 > counter:
			counter += 1
			if RunState.get_player_damage() / difficultCoef >= 2:
				difficultCoef += 1
			
			if counter % 2 == 0:
				maxEnemySpawn += counter


func createBattleEnemy(enemy):
	var enemyVerticalSpeed = enemy.verticalSpeed
	enemy.verticalSpeed = randf_range(enemyVerticalSpeed - 20, enemyVerticalSpeed + 20)	

	var enemyHorisontalSpeed = enemy.horisontalSpeed
	enemy.horisontalSpeed = randf_range(enemyHorisontalSpeed - 5, enemyHorisontalSpeed + 50)
	
	if difficultCoef < 5:
		enemy.coef =  1
	else:
		enemy.coef = difficultCoef - 4
		
	enemy.global_position = Vector2(pos.global_position.x + 50, randf_range(50, viewportRect.end.y - 50))
	SpawnService.spawn(enemy, get_parent())


func createShooterEnemy(enemy):
	var enemyVerticalSpeed = enemy.verticalSpeed
	enemy.verticalSpeed = randf_range(enemyVerticalSpeed - 20, enemyVerticalSpeed + 50)	
	
	var enemyHorisontalSpeed = enemy.horisontalSpeed
	enemy.horisontalSpeed = randf_range(enemyHorisontalSpeed - 5, enemyHorisontalSpeed + 50)
	enemy.coef = difficultCoef
	
	enemy.global_position = Vector2(pos.global_position.x, randf_range(25, viewportRect.end.y - 25))
	SpawnService.spawn(enemy, get_parent())


func createFastEnemy(enemy):
	var crntSpeed = enemy.horisontalSpeed
	var playerPos = RunState.get_player_position(Vector2(0.0, viewportRect.end.y / 2.0)).y
	
	enemy.horisontalSpeed = randf_range(crntSpeed - crntSpeed * 0.1, crntSpeed + crntSpeed * 0.2)
	enemy.coef = difficultCoef
	
	enemy.global_position = Vector2(pos.global_position.x, playerPos)			
	SpawnService.spawn(enemy, get_parent())
