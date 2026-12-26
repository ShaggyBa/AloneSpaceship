extends ParallaxBackground

@export var speedScroll = 200

var direction = Vector2(1, 0)
var _base_mirroring := {}
var _base_sprite_scales := {}


func _ready():
	$CPUParticles2D.emitting = true
	_cache_layout_defaults()
	
	if not ViewportLayout.play_area_changed.is_connected(_on_play_area_changed):
		ViewportLayout.play_area_changed.connect(_on_play_area_changed)
	
	_fit_to_play_area(ViewportLayout.get_play_rect())


func _process(delta):
	scroll_offset -= direction * speedScroll * delta


func _cache_layout_defaults() -> void:
	for child in get_children():
		if child is Sprite2D:
			_base_sprite_scales[child] = child.scale
		elif child is ParallaxLayer:
			_base_mirroring[child] = child.motion_mirroring
			for layer_child in child.get_children():
				if layer_child is Sprite2D:
					_base_sprite_scales[layer_child] = layer_child.scale


func _on_play_area_changed(play_rect: Rect2) -> void:
	_fit_to_play_area(play_rect)


func _fit_to_play_area(play_rect: Rect2) -> void:
	var play_size := play_rect.size
	var background := get_node_or_null("Sprite2D") as Sprite2D
	
	if background != null:
		_cover_sprite(background, play_size, true)

	for child in get_children():
		if child is ParallaxLayer:
			var base_mirroring: Vector2 = _base_mirroring.get(child, child.motion_mirroring)
			child.motion_mirroring = Vector2(
				maxf(base_mirroring.x, play_size.x + 64.0) if base_mirroring.x > 0.0 else 0.0,
				maxf(base_mirroring.y, play_size.y + 64.0) if base_mirroring.y > 0.0 else 0.0
			)
			
			for layer_child in child.get_children():
				if layer_child is Sprite2D:
					_cover_sprite(layer_child, play_size, false)

	var particles := get_node_or_null("CPUParticles2D") as CPUParticles2D

	if particles != null:
		particles.position = Vector2(play_rect.end.x - 20.0, play_rect.get_center().y)
		particles.emission_rect_extents = Vector2(1.0, play_size.y * 0.5)


func _cover_sprite(sprite: Sprite2D, play_size: Vector2, recenter: bool) -> void:
	if sprite.texture == null:
		return
	
	var texture_size := sprite.texture.get_size()
	
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return

	var base_scale: Vector2 = _base_sprite_scales.get(sprite, sprite.scale)
	
	var displayed := Vector2(texture_size.x * absf(base_scale.x), texture_size.y * absf(base_scale.y))
	
	if displayed.x <= 0.0 or displayed.y <= 0.0:
		return

	var cover := maxf(play_size.x / displayed.x, play_size.y / displayed.y)
	
	if recenter:
		cover = maxf(cover, 0.01)
		sprite.scale = base_scale * cover
		sprite.position = play_size * 0.5
		return

	if cover > 1.0:
		sprite.scale = base_scale * cover
	else:
		sprite.scale = base_scale
