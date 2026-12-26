extends Node2D

#создаем массив объектов из которого будем спавнить врагов
var preloadMeteors := [
preload("res://src/actors/Objects/meteorite/MeteoriteMain/meteorite.tscn"),
preload("res://src/actors/Objects/meteorite/MeteorCopy1/meteorite_2.tscn"),
preload("res://src/actors/Objects/meteorite/MeteorCopy2/meteorite_3.tscn")
]

@onready var timer := $SpawnTimer

@export var spawnTimer: float = 1.0

func _ready():
	randomize()
	timer.start(spawnTimer)
	
func _on_SpawnTimer_timeout():
	#спавн метеоров
	var yPos := ViewportLayout.get_random_spawn_y(0.0)
	var meteorPreload = preloadMeteors[randi() % preloadMeteors.size()]
	var meteor = meteorPreload.instantiate()
	meteor.position = Vector2(ViewportLayout.get_spawn_x(148.0), yPos)
	SpawnService.spawn(meteor, get_parent())
	#рестарт таймера
	timer.start(spawnTimer)
