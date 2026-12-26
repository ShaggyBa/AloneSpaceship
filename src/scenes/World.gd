extends Node

signal score_changed(score: float)
signal multiscore_changed(multiscore: float)


@export var multiscore: float = 1.0
@export var pointsToSpawnBoss: float = 1000.0



@onready var music = $Music
@onready var mc_instance = $MC
@onready var enemySpawner = $EnemySpawner
@onready var camera: Camera2D = $Camera2D
@onready var ready_marker: Marker2D = $positionToReady

@onready var plBoss = preload("res://src/actors/Boss/Boss.tscn")
@onready var newBack = preload("res://src/scenes/orangeLevel.tscn")


var orangeInst
var bossIsSpawning = false
var bossIsDefeating = false

var dec = 1
var points = 0

var currentMultiscore
var currentCountOfEnemies 

func _ready() -> void:
	RunState.reset_run()
	RunState.set_multiscore(multiscore)
	if music.stream != null:
		music.play()
	if not GameEvents.multiscore_bonus_requested.is_connected(_on_multiscore_bonus_requested):
		GameEvents.multiscore_bonus_requested.connect(_on_multiscore_bonus_requested)
	if not RunState.score_changed.is_connected(_on_run_state_score_changed):
		RunState.score_changed.connect(_on_run_state_score_changed)
	if not RunState.multiscore_changed.is_connected(_on_run_state_multiscore_changed):
		RunState.multiscore_changed.connect(_on_run_state_multiscore_changed)
	if not ViewportLayout.play_area_changed.is_connected(_on_play_area_changed):
		ViewportLayout.play_area_changed.connect(_on_play_area_changed)
	
	_sync_play_area(ViewportLayout.get_play_rect())
	


func _process(delta: float) -> void:
	if RunState.score / 1000 > dec and not bossIsSpawning:
		dec += 1
		add_multiscore(0.05)

	if not _is_boss_fight_active():
		RunState.add_score(delta * 100 * RunState.multiscore)

	points = int(RunState.score)

	if RunState.score >= pointsToSpawnBoss and not bossIsSpawning:
		var boss = plBoss.instantiate()
		boss.global_position = ViewportLayout.get_boss_spawn_position()
		boss.connect("boss_defeated", Callable(self, "_onBossDefeated"))
		
		SpawnService.spawn(boss, self)
		
		currentMultiscore = RunState.multiscore
		set_multiscore(0.0)
		
		currentCountOfEnemies = enemySpawner.maxEnemySpawn
		enemySpawner.maxEnemySpawn = 0
		
		bossIsSpawning = true



func _onBossDefeated():
	set_multiscore(currentMultiscore)
	bossIsDefeating = true
	changeLevel()


func changeLevel():
	orangeInst = newBack.instantiate()
	SpawnService.spawn(orangeInst, self)
	$blueLevel.queue_free()	
	enemySpawner.maxEnemySpawn = currentCountOfEnemies
	


func _on_Music_finished() -> void:
	if not mc_instance.isDead:	
		await get_tree().create_timer(10).timeout
		if music.stream != null:
			music.play()


func set_multiscore(value: float) -> void:
	RunState.set_multiscore(value)
	multiscore = RunState.multiscore


func add_multiscore(value: float) -> void:
	if bossIsSpawning and not bossIsDefeating:
		currentMultiscore += value
		return
	set_multiscore(RunState.multiscore + value)


func _on_multiscore_bonus_requested(amount: float) -> void:
	add_multiscore(amount)


func _on_run_state_score_changed(new_score: float) -> void:
	points = int(new_score)
	score_changed.emit(new_score)


func _on_run_state_multiscore_changed(new_multiscore: float) -> void:
	multiscore = new_multiscore
	multiscore_changed.emit(multiscore)


func _is_boss_fight_active() -> bool:
	return bossIsSpawning and not bossIsDefeating


func _on_play_area_changed(play_rect: Rect2) -> void:
	_sync_play_area(play_rect)


func _sync_play_area(play_rect: Rect2) -> void:
	if camera != null:
		camera.position = play_rect.get_center()
	
	if ready_marker != null:
		ready_marker.position = ViewportLayout.get_ready_position()
	
	_place_spawner_on_right_edge($EnemySpawner, 16.0)
	_place_spawner_on_right_edge($ActiveBonusSpawner, 8.0)
	_place_spawner_on_right_edge($PassiveBonusSpawner, 8.0)
	_place_spawner_on_right_edge($MeteoriteSpawner, 148.0)


func _place_spawner_on_right_edge(spawner: Node, extra_margin: float) -> void:
	if spawner == null:
		return
	var marker := spawner.get_node_or_null("Marker2D") as Node2D
	if marker == null:
		return
	marker.global_position.x = ViewportLayout.get_spawn_x(extra_margin)
