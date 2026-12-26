extends Node2D

@export var nextSpawnTime: float = 1.0

@export var damageBonus: bool = true
@export var hpBonus: bool = true
@export var shootSpeedBonus: bool = true
@export var multiplayerBonus: bool = true
@export var speedBonus: bool = true


@onready var pDamageBonus:Dictionary = {
	"obj": preload("res://src/actors/Objects/Bonuses/PassiveBonus/passiveDamage/PassiveDamage.tscn"),
	"isSpawning": damageBonus	
}

@onready var pHpBonus:Dictionary = {
	"obj": preload("res://src/actors/Objects/Bonuses/PassiveBonus/passiveHP/PassiveHP.tscn"),
	"isSpawning": hpBonus	
}

@onready var pShootSpeedBonus:Dictionary = {
	"obj": preload("res://src/actors/Objects/Bonuses/PassiveBonus/passiveShootSpeed/PassiveSpeedShoot.tscn"),	
	"isSpawning": shootSpeedBonus	
}

@onready var pMultiplayerBonus:Dictionary = {
	"obj": preload("res://src/actors/Objects/Bonuses/PassiveBonus/passiveMulti/PassiveMulti.tscn"),
	"isSpawning": multiplayerBonus	
}

@onready var pSpeedBonus:Dictionary = {
	"obj": preload("res://src/actors/Objects/Bonuses/PassiveBonus/passiveSpeedMC/PassiveSpeedMC.tscn"),
	"isSpawning": speedBonus	
}

# Создаем массив всех объектов-бонусов
@onready var preloadedBonuses = [
	pDamageBonus, 
	pHpBonus, 
	pMultiplayerBonus, 
	pShootSpeedBonus, 
	pSpeedBonus
]

@onready var spawnTimer = $SpawnTimer

var counter = 0

var activeBonuses = []

func _ready():
	randomize()

	spawnTimer.start(nextSpawnTime)
	
	# Оставляем только активные бонусы
	for bonus in preloadedBonuses:
		if bonus["isSpawning"]:
			activeBonuses.append(bonus)
	

func _on_SpawnTimer_timeout():
	var currentScore = RunState.score
	
	if activeBonuses:
		var bonusPreloaded = activeBonuses[randi() % activeBonuses.size()]
		
		var bonus = bonusPreloaded["obj"].instantiate()
		

		# Position 
		bonus.position = Vector2(ViewportLayout.get_spawn_x(58.0), ViewportLayout.get_random_spawn_y(30.0))
		
		
			
		SpawnService.spawn(bonus, get_parent())
	
	# Restart timer
		spawnTimer.set_wait_time(randf_range(nextSpawnTime, nextSpawnTime * 2))
		spawnTimer.start()
		
