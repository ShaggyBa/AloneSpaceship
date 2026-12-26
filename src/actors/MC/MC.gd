extends Area2D
class_name MC

signal health_changed(current_hp: int, max_hp: int)
signal stats_changed(stats: Dictionary)
signal bonus_applied(bonus_type: StringName, source: Node)

var ship_stats: ShipStats
var ship_movement: ShipMovement
var weapon_controller: WeaponController
var bonus_receiver: BonusReceiver

@export var mcSpeed: float = 200.0 # cкорость полета корабля
@export var mcVSpeed: float = 300.0 # cкорость вертикального движения корабля

@export var mcHP: int = 5
@export var mcShootSpeed: float = 0.5
@export var mcDamage: int = 1

@export var delayShieldRestoring: float = 0.3

@export var duringShieldBonus: float = 2.0
@export var duringDamageBonus: float = 5.0

@export var coef_hp_bonus: float = 10.0
@export var coef_dmg_bonus: int = 2
@export var coef_shoot_delay_bonus: float = 0.05

var plShoot = preload("res://src/actors/Projectiles/MCShoot/MCShoot.tscn")
var shootBonus = preload("res://src/actors/Projectiles/BonusShoot/ShootBonus.tscn")

var pFullHP = preload("res://src/Assets/Sprites/MainShip/model/States/FullHP.png")
var pSemiHP = preload("res://src/Assets/Sprites/MainShip/model/States/SemiHP.png")
var pLowHP = preload("res://src/Assets/Sprites/MainShip/model/States/LowHP.png")
var pVeryLowHP = preload("res://src/Assets/Sprites/MainShip/model/States/VeryLowHP.png")


@onready var muzzle = $Muzzle
@onready var shield = $Shield
@onready var sprite = $MCSprite
@onready var engineSprite = $EngineSprite
@onready var crushEffects = $CrushEffects
@onready var collision = $CollisionShape2D

@onready var hitSound = $Audio/Hit
@onready var shotSound = $Audio/ShotSound
@onready var shieldHitSound = $Audio/ShieldHit
@onready var gameOverSound = $Audio/ShieldHit
@onready var destroyed = $Audio/Destroyed
@onready var ricochet = $Audio/Ricochet
@onready var activeBonusSound = $Audio/ActiveBonus
@onready var passiveBonusSound = $Audio/PassiveBonus

@onready var passiveBonusSpawner = get_parent().get_node_or_null("PassiveBonusSpawner")

var maxHP: int = 0
var startMCSpeed: float = 0.0
var start_shoot_delay: float = 0.0

var inputVector = Vector2.ZERO # вектор скорости
var viewportSize : Vector2


var timerShooting: Timer = null
var timerBonusShooting: Timer = null
var timerShieldRestoring = Timer.new()
var timerDuringShieldBonus = Timer.new()
var timerDuringDamageBonus = Timer.new()


var tickRateDamage = Timer.new()

var shootScale = Vector2(1.0, 1.0)

var game_over = InputEventAction.new()


var count_of_dmg_bonus = 0
var count_of_shoot_delay_bonus = 0


var isInvicibility = false
var isDamageUp = false
var isDead = false


func _ready() -> void:
	Main.MC = $"."
	
	viewportSize = ViewportLayout.get_play_size()
	init_mc_components()
	_apply_play_area_bounds()
	if not ViewportLayout.play_area_changed.is_connected(_on_play_area_changed):
		ViewportLayout.play_area_changed.connect(_on_play_area_changed)
	RunState.register_player(self)

	setTimerInvincibility()
	setTimerShieldBonus()
	setTimerDamageBonus()
	
	setTickRateDamage()
	
	game_over.action = "over"
	game_over.pressed = true
	changeState()
	emit_runtime_state()
		
	
	
func _process(_delta: float) -> void:
	shooting()
	shieldEffect()
	
	
func _physics_process(delta) -> void:
	spaceshipMove(delta)
	
	
func setTimerShooting()->void:
	if timerShooting == null:
		timerShooting = Timer.new()
	timerShooting.set_one_shot(true)
	timerShooting.set_wait_time(mcShootSpeed)
	add_child(timerShooting)
	
	
func setTimerBonusShooting()->void:
	if timerBonusShooting == null:
		timerBonusShooting = Timer.new()
	timerBonusShooting.set_one_shot(true)
	timerBonusShooting.set_wait_time(mcShootSpeed)
	add_child(timerBonusShooting)
	
	
func setTimerInvincibility()->void:
	timerShieldRestoring.set_one_shot(true)
	timerShieldRestoring.set_wait_time(delayShieldRestoring)
	add_child(timerShieldRestoring)
	
	
func setTimerShieldBonus()->void:
	timerDuringShieldBonus.set_one_shot(true)
	add_child(timerDuringShieldBonus)
	timerDuringShieldBonus.connect("timeout", Callable(self, "disabledShieldBonus"))
	
	
func setTimerDamageBonus()->void:
	timerDuringDamageBonus.set_one_shot(true)
	add_child(timerDuringDamageBonus)
	timerDuringDamageBonus.connect("timeout", Callable(self, "disabledDamageBonus"))


func setTickRateDamage()->void:
	tickRateDamage.set_one_shot(true)
	tickRateDamage.set_wait_time(1.0)
	tickRateDamage.connect("timeout", Callable(self, "_on_tickRateDamage_timeout"))
	add_child(tickRateDamage)
	

func shooting():
	if isDead:
		return
	
	if Input.is_action_pressed("shoot") or Input.is_action_pressed("ui_accept"):
		weapon_controller.try_shoot(isDamageUp, shootScale)
		
	
func create_shoot():
	weapon_controller.fire(isDamageUp, shootScale)


func spaceshipMove(delta):
	if isDead:
		return
	inputVector = ship_movement.read_input_direction()
	changeStateEngine(inputVector)
	changePosition(inputVector, delta)
	

func changePosition(vector:Vector2, delta:float):
	ship_movement.move(vector, delta)
	 

func takeDamage(damage):
	if isInvicibility:
		ricochet.play()
	elif isDead:
		return
	else:	
		if timerShieldRestoring.is_stopped():
			shieldHitSound.play()
			await get_tree().create_timer(0.15).timeout
			timerShieldRestoring.start()
		else:
			ship_stats.take_damage(damage)
			sync_stats_from_component()
				
			changeState()
			emit_runtime_state()
			
			
			hitSound.play()
			
			if mcHP <= 0 and not isDead:
				death()


func take_damage(amount: float, _source: Node = null, _damage_type: StringName = &"default") -> void:
	takeDamage(amount)


func burning(delay:int):
	if isInvicibility or isDead:
		return

	sprite.modulate = "00ff6a"				
	for _i in range(delay):
		tickRateDamage.start()
		await tickRateDamage.timeout
	sprite.modulate = "ffffff"				
	

func shieldEffect():
	if isDead:
		return
	if timerShieldRestoring.is_stopped():
		shield.visible = true
		shield.play()
	else:
		shield.visible = false
		shield.stop()
func changeState():
	var MCCurrentState = float(mcHP) / float(maxHP)
	if MCCurrentState >= 0.8: 
		crushEffects.emitting = false		
		sprite.animation = "FullHP"
	elif MCCurrentState >= 0.6:
		crushEffects.emitting = true			
		sprite.animation = "SemiHP"
	elif MCCurrentState >= 0.4:
		crushEffects.emitting = true					
		sprite.animation = "LowHP"
		crushEffects.amount = 10		
	else: 
		crushEffects.emitting = true	
		sprite.animation = "VeryLowHP"
		crushEffects.amount = 15


func changeStateEngine(vector: Vector2):
	if vector.x == 0 and vector.y == 0:
		engineSprite.play("idle")
	else:
		engineSprite.set_animation("powering")
	engineSprite.play()


func play_bonus_sound(player: AudioStreamPlayer) -> void:
	if player == null or player.stream == null:
		return
	player.stop()
	player.play()


func apply_bonus(area: Area2D) -> bool:
	return bonus_receiver.apply_bonus(area)


func _on_MC_area_entered(area):
	if apply_bonus(area):
		return

	if area.is_in_group("damageable"):
		timerDuringShieldBonus.stop()
		if timerDuringShieldBonus.is_stopped():
			disabledShieldBonus()
		
			
func heal(amount: float = -1.0):
	var heal_amount := amount
	if heal_amount < 0.0:
		heal_amount = maxHP / 2.0
	ship_stats.heal(heal_amount)
	sync_stats_from_component()
	changeState()
	emit_runtime_state()
	
		

func damageBonus(duration: float = -1.0):
	isDamageUp = true
	ship_stats.set_damage_up(true)
	timerDuringDamageBonus.start(duringDamageBonus if duration < 0.0 else duration)
	weapon_controller.stop_timers()
	
func disabledDamageBonus():
	isDamageUp = false
	ship_stats.set_damage_up(false)
		
	
func shieldBonus(duration: float = -1.0):
	isInvicibility = true
	ship_stats.set_invincible(true)
	timerDuringShieldBonus.start(duringShieldBonus if duration < 0.0 else duration)
	timerShieldRestoring.stop()
	shield.animation = "invincibility"


func disabledShieldBonus():
	isInvicibility = false
	ship_stats.set_invincible(false)
	shield.animation = "autoshield"


func addPassiveDamageBonus(amount: int = 2):
	count_of_dmg_bonus += 1	
	ship_stats.add_passive_damage(amount)
	sync_stats_from_component()
	if shootScale < Vector2(2.5, 2.5):
		shootScale += Vector2(0.25 / count_of_dmg_bonus, 0.25 / count_of_dmg_bonus)
	emit_runtime_state()
	
	
func addPassiveSpeed(percent: float = 0.05):
	ship_stats.add_passive_speed(percent, 900.0)
	sync_stats_from_component()
		
	if delayShieldRestoring > 1:
		delayShieldRestoring -= 0.1
		timerShieldRestoring.set_wait_time(delayShieldRestoring) 
	emit_runtime_state()
	
	
func addPassiveMultiscoreBonus(amount: float = 0.25):
	GameEvents.request_multiscore_bonus(amount)
	
	if passiveBonusSpawner != null and passiveBonusSpawner.nextSpawnTime > 3:
		passiveBonusSpawner.nextSpawnTime -= 0.1
	
	
func addPassiveShootSpeedBonus(amount: float = -1.0):
	if mcShootSpeed > 0.05:
		var bonus_amount := coef_shoot_delay_bonus if amount < 0.0 else amount
		count_of_shoot_delay_bonus += 1
		ship_stats.add_passive_shoot_speed(bonus_amount)
		sync_stats_from_component()
		weapon_controller.update_fire_rate()
		emit_runtime_state()
	

func addPassiveMaxHPBonus(amount: int = 0):
	var coef = amount
	if coef <= 0:
		coef = int(round(10 + maxHP * 0.1))
	ship_stats.add_passive_max_hp(coef)
	sync_stats_from_component()
	emit_runtime_state()


func death():
	if isDead:
		return
	isDead = true
	RunState.end_run(&"player_dead")
	
	var music_player := get_parent().get_node_or_null("Music")
	if music_player != null:
		music_player.stop()
	
	collision.queue_free()
	destroyed.play()
	shield.queue_free()
	sprite.animation = "Death"
	sprite.modulate = "ffffff" 
	sprite.play()
	sprite.connect("animation_finished", Callable(self, "_on_Destroyed"))


func _on_Destroyed():
	Input.parse_input_event(game_over)


func _on_tickRateDamage_timeout():
	takeDamage(mcHP * 0.2)
	sprite.modulate = "ffffff"


func get_stats_snapshot() -> Dictionary:
	return ship_stats.get_snapshot()


func emit_runtime_state() -> void:
	var snapshot := get_stats_snapshot()
	health_changed.emit(int(snapshot["hp"]), int(snapshot["max_hp"]))
	stats_changed.emit(snapshot)
	GameEvents.emit_health_changed(int(snapshot["hp"]), int(snapshot["max_hp"]))
	GameEvents.emit_ship_stats_changed(snapshot)


func emit_bonus_event(bonus_type: StringName, source: Node) -> void:
	bonus_applied.emit(bonus_type, source)
	GameEvents.emit_bonus_applied(bonus_type, source)
	emit_runtime_state()


func init_mc_components() -> void:
	ship_stats = ShipStats.new()
	ship_stats.name = "ShipStats"
	add_child(ship_stats)
	ship_stats.configure(mcHP, mcSpeed, mcVSpeed, mcDamage, mcShootSpeed)
	ship_stats.health_changed.connect(_on_ship_stats_health_changed)
	ship_stats.stats_changed.connect(_on_ship_stats_changed)

	maxHP = ship_stats.get_max_hp()
	startMCSpeed = (mcSpeed + mcVSpeed) / 2.0
	start_shoot_delay = mcShootSpeed

	ship_movement = ShipMovement.new()
	ship_movement.name = "ShipMovement"
	add_child(ship_movement)
	ship_movement.configure(self, mcSpeed, mcVSpeed)
	_apply_play_area_bounds()

	weapon_controller = WeaponController.new()
	weapon_controller.name = "WeaponController"
	add_child(weapon_controller)
	weapon_controller.configure(self, muzzle, ship_stats, plShoot, shootBonus, shotSound)
	weapon_controller.set_direction(Vector2.RIGHT)
	weapon_controller.set_projectile_parent(get_parent())

	bonus_receiver = BonusReceiver.new()
	bonus_receiver.name = "BonusReceiver"
	add_child(bonus_receiver)
	bonus_receiver.configure(self, activeBonusSound, passiveBonusSound)
	bonus_receiver.bonus_applied.connect(emit_bonus_event)

	RunState.register_player_stats(ship_stats)
	sync_stats_from_component()


func sync_stats_from_component() -> void:
	var snapshot := ship_stats.get_snapshot()
	mcHP = int(snapshot["hp"])
	maxHP = int(snapshot["max_hp"])
	mcSpeed = float(snapshot["horizontal_speed"])
	mcVSpeed = float(snapshot["vertical_speed"])
	mcShootSpeed = float(snapshot["shoot_delay"])
	mcDamage = int(snapshot["damage"])
	isInvicibility = bool(snapshot["is_invincible"])
	isDamageUp = bool(snapshot["is_damage_up"])
	if ship_movement != null:
		ship_movement.set_speed(mcSpeed, mcVSpeed)
	if weapon_controller != null:
		weapon_controller.update_fire_rate()


func get_ship_stats_node() -> ShipStats:
	return ship_stats


func _on_ship_stats_health_changed(_current_hp: int, _max_hp: int) -> void:
	sync_stats_from_component()


func _on_ship_stats_changed(_snapshot: Dictionary) -> void:
	sync_stats_from_component()


func _apply_play_area_bounds() -> void:
	viewportSize = ViewportLayout.get_play_size()
	if ship_movement == null:
		return
	ship_movement.set_bounds(ViewportLayout.get_player_bounds())


func _on_play_area_changed(_play_rect: Rect2) -> void:
	_apply_play_area_bounds()
