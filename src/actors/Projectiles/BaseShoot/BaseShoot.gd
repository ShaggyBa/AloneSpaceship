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
		DamageService.apply_damage(area, damage, self, &"projectile")
		var shootEffect = pShootEffect.instantiate()
		shootEffect.position = position
		SpawnService.spawn(shootEffect, get_parent())
		if area.is_in_group("enemy"):
			if damage > area.enemyHP :
				damage -= area.enemyHP
				return
		queue_free()
