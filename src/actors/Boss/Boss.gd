extends Area2D


@export var bossAttackDelay: float = 2.0
@export var verticalSpeed: float = 100.0
@export var horisontalSpeed: float = 75.0
@export var bossHP: int = 50
@export var bossDamage: int = 10
@export var beamAimSpeed: float = 0.5
@export var beamAimMinSpeed: float = 0.12
@export var beamAimSlowdownAngle: float = 0.35


signal boss_defeated


@onready var viewportRect = get_viewport_rect()
@onready var canShoot = true


@onready var aSprite = $Sprite2D
@onready var engine = $Engine
@onready var attackSound = $Attack
@onready var takeDamageSound = $TakeDamage
@onready var muzzle = $muzzle


@onready var _target = RunState.player
@onready var plShoot = preload("res://src/actors/Projectiles/BossShoot/BossShoot.tscn")
@onready var viewportEndX = viewportRect.end.x + 210


var directionY = 1
var directionX = -1

var timerRay = Timer.new()
var timerShooting = Timer.new()

var stateChanged = false
var isReady = false
var isDeath = false
var isAttacking = false
var maxHP
var ready_position := Vector2.ZERO

func _ready() -> void:
	ready_position = get_ready_position()
	improve_stats()
	aSprite.play()
	engine.play()
	setTimerShooting()
	

func _physics_process(delta):
	moving(delta)
	
	
func _process(_delta: float) -> void:
	shooting()


func setTimerShooting()->void:
	timerShooting.set_one_shot(true)
	timerShooting.set_wait_time(bossAttackDelay)
	add_child(timerShooting)



func shooting():
	if isAttacking or not timerShooting.is_stopped() or not canShoot or not isReady:
		return

	isAttacking = true
	await _perform_attack()
	isAttacking = false

	if canShoot and not isDeath:
		timerShooting.start()


func _perform_attack() -> void:
	var attack_duration := get_attack_animation_duration()
	aSprite.play("attack")
	aSprite.set_frame_and_progress(0, 0.0)
	attackSound.play()

	if isDeath:
		return

	if stateChanged:
		_spawn_beam(attack_duration, deg_to_rad(-7.0))
		_spawn_beam(attack_duration, deg_to_rad(7.0))
	else:
		_spawn_beam(attack_duration, 0.0)

	await get_tree().create_timer(attack_duration).timeout
	if isDeath:
		return
	aSprite.play("idle")


func _spawn_beam(duration: float, aim_offset: float) -> void:
	var beam = plShoot.instantiate()
	beam.damage = bossDamage
	beam.rayDuracity = duration
	beam.source_boss = self
	beam.aim_offset = aim_offset
	beam.aimSpeed = beamAimSpeed
	beam.aimMinSpeed = beamAimMinSpeed
	beam.aimSlowdownAngle = beamAimSlowdownAngle
	beam.global_position = muzzle.global_position
	SpawnService.spawn(beam)
	beam.global_position = muzzle.global_position


func get_attack_animation_duration() -> float:
	var frames: SpriteFrames = aSprite.sprite_frames
	var animation_name := "attack"
	var frame_count := frames.get_frame_count(animation_name)
	var total_duration := 0.0

	for frame_index in frame_count:
		total_duration += frames.get_frame_duration(animation_name, frame_index)

	var animation_speed: float = frames.get_animation_speed(animation_name) * aSprite.speed_scale
	if animation_speed <= 0.0:
		return 0.01
	return total_duration / animation_speed
		

func takeDamage(amount):
	if isDeath:
		return
	bossHP -= amount
	takeDamageSound.play()	
	changeState()
	if bossHP <= 0:
		death()


func take_damage(amount: float, _source: Node = null, _damage_type: StringName = &"default") -> void:
	takeDamage(amount)


func moving(delta:float) :
	global_position.x += horisontalSpeed * delta * directionX
	global_position.y += verticalSpeed * delta * directionY
	
	if global_position.y < viewportRect.position.y + 50 \
	or global_position.y > viewportRect.end.y - 50:
		directionY *= -1
		
	if global_position.x < viewportRect.end.x / 2 \
	or global_position.x > viewportEndX:
		directionX *= -1

	if global_position.x <= ready_position.x and not isReady:
		viewportEndX -= 290
		isReady = true
		
func _on_VisibilityNotifier2D_screen_exited():
	queue_free()


func _on_Boss_area_entered(area):
	if area is MC:
		DamageService.apply_damage(area, bossDamage * 5, self, &"collision")
		bossHP -= area.mcDamage * 10


func _on_Death_animation_finished():
	bossDefeated()
	queue_free()


func changeState():
	if float(bossHP) / float(maxHP) <= 0.5 and not stateChanged:
		bossAttackDelay = 1		
		timerShooting.set_wait_time(bossAttackDelay)
		aSprite.modulate = "f76969"

		aSprite.speed_scale = 2
		bossDamage *= floor(1.5)
		attackSound.pitch_scale = 2
		verticalSpeed *= 2
		horisontalSpeed *= 2.5

		stateChanged = true
		

func improve_stats():
	var target_max_hp: float = RunState.get_player_max_hp(1.0)
	var target_shoot_delay: float = max(RunState.get_player_shoot_delay(1.0), 0.01)
	var target_damage: float = RunState.get_player_damage(1.0)
	bossHP += target_max_hp * (1.0 / target_shoot_delay) + target_damage * \
	(1.0 / target_shoot_delay)
	
	bossDamage += randf_range(target_damage / 2.0, target_damage)

	maxHP = bossHP

func death():
	if isDeath:
		return
	isDeath = true
	canShoot = false
	
	engine.queue_free()
	
	$CollisionPolygon2D.queue_free()	
	
	var death_finished := Callable(self, "_on_Death_animation_finished")
	if not aSprite.animation_finished.is_connected(death_finished):
		aSprite.animation_finished.connect(death_finished)
	aSprite.play("Death")
	aSprite.set_frame_and_progress(0, 0.0)
	verticalSpeed *= 0.1
	horisontalSpeed *= 0.1
	$Destroyed.play()
	

func bossDefeated():
	# Код, выполняемый при победе над боссом
	emit_signal("boss_defeated")


func get_ready_position() -> Vector2:
	var marker := get_tree().get_first_node_in_group("enemy_ready_position") as Node2D
	if marker != null:
		return marker.global_position
	return Vector2(viewportRect.end.x / 2, viewportRect.end.y / 2)
