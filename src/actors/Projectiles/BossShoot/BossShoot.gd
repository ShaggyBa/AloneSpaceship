extends Area2D


@export var rayDuracity: float = 2.0
@export var beamLength: float = 1400.0
@export var beamScale: float = 2.0
@export var speed: float = 750.0
@export var aimSpeed: float = 0.5
@export var aimMinSpeed: float = 0.12
@export var aimSlowdownAngle: float = 0.35

const TILE_THICKNESS := 18.0
const FRAME_DURATION := 0.125

@onready var timerRayDuracity = $TimerRayDuracity
@onready var raySprite = $Ray
@onready var beamLine = $BeamLine
@onready var collisionShape = $CollisionShape2D

var damage
var source_boss: Node2D
var aim_offset: float = 0.0
var hit_targets: Dictionary = {}
var current_length: float = 0.0
var beam_textures: Array[Texture2D] = []
var anim_time: float = 0.0


func _ready() -> void:
	timerRayDuracity.start(rayDuracity)
	_follow_source()
	_aim_at_player()
	_build_beam()
	_set_beam_length(0.0)
	raySprite.hide()


func _physics_process(delta: float) -> void:
	if source_boss != null:
		if not is_instance_valid(source_boss) or source_boss.isDeath:
			queue_free()
			return
		_follow_source()

	_track_player(delta)

	if current_length < beamLength:
		_set_beam_length(minf(beamLength, current_length + speed * delta))

	_animate_beam(delta)
	_damage_overlapping_targets()


func _follow_source() -> void:
	if source_boss == null or not is_instance_valid(source_boss):
		return
	if source_boss.muzzle != null:
		global_position = source_boss.muzzle.global_position


func _aim_at_player() -> void:
	rotation = _get_desired_rotation()


func _track_player(delta: float) -> void:
	var desired_rotation := _get_desired_rotation()
	var angle_error := absf(angle_difference(rotation, desired_rotation))
	var turn_speed := _get_tracking_speed(angle_error)
	rotation = rotate_toward(rotation, desired_rotation, turn_speed * delta)


func _get_tracking_speed(angle_error: float) -> float:
	var max_speed := maxf(aimSpeed, 0.0)
	var min_speed := clampf(aimMinSpeed, 0.0, max_speed)
	if aimSlowdownAngle <= 0.0:
		return max_speed

	var weight := clampf(angle_error / aimSlowdownAngle, 0.0, 1.0)
	weight = weight * weight * (3.0 - 2.0 * weight)
	return lerpf(min_speed, max_speed, weight)


func _get_desired_rotation() -> float:
	var target := RunState.get_player_position(global_position + Vector2.LEFT)
	return global_position.direction_to(target).angle() + aim_offset


func _build_beam() -> void:
	var tile_thickness := TILE_THICKNESS * beamScale
	beam_textures = _make_beam_textures()

	beamLine.clear_points()
	beamLine.add_point(Vector2.ZERO)
	beamLine.add_point(Vector2.ZERO)
	beamLine.width = tile_thickness
	beamLine.texture_mode = Line2D.LINE_TEXTURE_TILE
	beamLine.joint_mode = Line2D.LINE_JOINT_SHARP
	beamLine.begin_cap_mode = Line2D.LINE_CAP_BOX
	beamLine.end_cap_mode = Line2D.LINE_CAP_BOX
	if not beam_textures.is_empty():
		beamLine.texture = beam_textures[0]

	var shape := RectangleShape2D.new()
	shape.size = Vector2(1.0, tile_thickness)
	collisionShape.shape = shape
	collisionShape.position = Vector2(0.5, 0.0)
	collisionShape.disabled = true


func _make_beam_textures() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	var frames: SpriteFrames = raySprite.sprite_frames
	if frames == null:
		return textures

	for frame_index in frames.get_frame_count("default"):
		var frame_texture := frames.get_frame_texture("default", frame_index)
		if frame_texture == null:
			continue
		var image := frame_texture.get_image()
		if image == null:
			continue
		image.rotate_90(COUNTERCLOCKWISE)
		textures.append(ImageTexture.create_from_image(image))

	return textures


func _set_beam_length(length: float) -> void:
	current_length = clampf(length, 0.0, beamLength)
	beamLine.set_point_position(1, Vector2(current_length, 0.0))

	if current_length <= 1.0:
		collisionShape.disabled = true
		beamLine.visible = false
		return

	beamLine.visible = true
	collisionShape.disabled = false
	var tile_thickness := TILE_THICKNESS * beamScale
	var shape := collisionShape.shape as RectangleShape2D
	shape.size = Vector2(current_length, tile_thickness)
	collisionShape.position = Vector2(current_length * 0.5, 0.0)


func _animate_beam(delta: float) -> void:
	if beam_textures.is_empty():
		return
	anim_time += delta
	var frame_index := int(anim_time / FRAME_DURATION) % beam_textures.size()
	beamLine.texture = beam_textures[frame_index]


func _damage_overlapping_targets() -> void:
	for area in get_overlapping_areas():
		_try_hit(area)


func _try_hit(area: Area2D) -> void:
	if area == null or hit_targets.has(area):
		return
	if not (area.is_in_group("damageable") or area is MC):
		return

	hit_targets[area] = true
	DamageService.apply_damage(area, damage, self, &"projectile")

	if area is MC:
		area.burning(maxi(1, int(ceil(rayDuracity))))


func _on_TimerRayDuracity_timeout() -> void:
	queue_free()


func _on_BossShoot_area_entered(area: Area2D) -> void:
	_try_hit(area)


func _on_BossShoot_area_exited(area: Area2D) -> void:
	hit_targets.erase(area)
