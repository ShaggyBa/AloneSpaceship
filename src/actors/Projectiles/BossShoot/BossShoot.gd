extends Area2D


@export var rayDuracity: float = 2.0
@export var speed: float = 750.0


@onready var timerRayDuracity = $TimerRayDuracity
@onready var raySprite = $Ray


@onready var _target = RunState.get_player_position()
var targetPos = Vector2.ZERO


var damage


func _ready() -> void:
	timerRayDuracity.start(rayDuracity)
	raySprite.play()
	var angle = get_angle_to(_target)
	targetPos = Vector2(cos(angle), sin(angle))
	
	rotation = _target.angle_to_point(position)


func _physics_process(delta: float) -> void:
	global_position += targetPos * speed * delta
	

func _on_TimerRayDuracity_timeout() -> void:
	queue_free()


func _on_BossShoot_area_entered(area: Area2D) -> void:
	if area.is_in_group("damageable") or area is MC:
		DamageService.apply_damage(area, damage, self, &"projectile")
		
		if area is MC:
			area.burning(int(rayDuracity))
		
