extends Area2D

class_name ShootClass

@export var shootSpeed: float = 1000.0
@export var direction: Vector2 = Vector2.RIGHT


var pShootEffect = preload("res://src/actors/Projectiles/BaseShootEffect/BaseShootEffect.tscn")

var damage

func _physics_process(delta):
	global_position += direction.normalized() * shootSpeed * delta

# Когда выстрел покидает экран
func _on_VisibilityNotifier2D_screen_exited() -> void:
	queue_free()


func _on_Shoot_area_entered(area):
	if (area.is_in_group("damageable")):
		var remaining_hp := _get_target_hp(area)
		DamageService.apply_damage(area, damage, self, &"projectile")
		var shootEffect = pShootEffect.instantiate()
		shootEffect.position = position
		SpawnService.spawn(shootEffect, get_parent())
		if remaining_hp > 0.0 and damage > remaining_hp:
			damage -= remaining_hp
			return
		queue_free()


func _get_target_hp(area: Node) -> float:
	for property_name in ["enemyHP", "meteoriteHP", "bossHP"]:
		var value = area.get(property_name)
		if value != null:
			return float(value)
	return 0.0
