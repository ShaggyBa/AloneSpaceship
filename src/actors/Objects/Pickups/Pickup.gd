extends Area2D
class_name Pickup

@export var pickup_resource: PickupResource
@export var speed: float = 500.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	if sprite.sprite_frames != null:
		sprite.play()


func _physics_process(delta: float) -> void:
	global_position.x -= speed * delta


func _on_visibility_notifier_2d_screen_exited() -> void:
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area is MC and area.apply_bonus(self):
		queue_free()
