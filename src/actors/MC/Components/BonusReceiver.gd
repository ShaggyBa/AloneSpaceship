extends Node
class_name BonusReceiver

signal bonus_applied(bonus_type: StringName, source: Node)

var ship: Node = null
var active_bonus_sound: AudioStreamPlayer = null
var passive_bonus_sound: AudioStreamPlayer = null


func configure(target_ship: Node, active_sound: AudioStreamPlayer, passive_sound: AudioStreamPlayer) -> void:
	ship = target_ship
	active_bonus_sound = active_sound
	passive_bonus_sound = passive_sound


func apply_bonus(area: Area2D) -> bool:
	if ship == null or area == null or area.has_meta("bonus_applied"):
		return false

	var pickup_resource = area.get("pickup_resource")
	if pickup_resource != null:
		area.set_meta("bonus_applied", true)
		return _apply_pickup_resource(pickup_resource, area)

	return _apply_legacy_groups(area)


func _apply_pickup_resource(resource: PickupResource, source: Node) -> bool:
	var kind := StringName(resource.kind)
	var sound := passive_bonus_sound if kind == &"passive" else active_bonus_sound
	_play_bonus_sound(sound)

	match StringName(resource.effect):
		&"heal":
			ship.heal(resource.value)
		&"shield":
			ship.shieldBonus(resource.duration)
		&"damage_bonus":
			ship.damageBonus(resource.duration)
		&"passive_damage":
			ship.addPassiveDamageBonus(int(resource.value))
		&"passive_shoot_speed":
			ship.addPassiveShootSpeedBonus(resource.value)
		&"passive_max_hp":
			ship.addPassiveMaxHPBonus(int(resource.value))
		&"passive_multiscore":
			ship.addPassiveMultiscoreBonus(resource.value)
		&"passive_speed":
			ship.addPassiveSpeed(resource.value)
		_:
			return false

	_emit_bonus(StringName(resource.effect), source)
	return true


func _apply_legacy_groups(area: Area2D) -> bool:
	if area.is_in_group("ActiveBonus"):
		area.set_meta("bonus_applied", true)
		_play_bonus_sound(active_bonus_sound)
		if area.is_in_group("Heal"):
			ship.heal()
			_emit_bonus(&"heal", area)
		elif area.is_in_group("ShieldBonus"):
			ship.shieldBonus()
			_emit_bonus(&"shield", area)
		elif area.is_in_group("DamageBonus"):
			ship.damageBonus()
			_emit_bonus(&"damage", area)
		return true

	if area.is_in_group("PassiveBonus"):
		area.set_meta("bonus_applied", true)
		_play_bonus_sound(passive_bonus_sound)
		if area.is_in_group("addDamage"):
			ship.addPassiveDamageBonus()
			_emit_bonus(&"passive_damage", area)
		elif area.is_in_group("addShootSpeed"):
			ship.addPassiveShootSpeedBonus()
			_emit_bonus(&"passive_shoot_speed", area)
		elif area.is_in_group("addMaxHP"):
			ship.addPassiveMaxHPBonus()
			_emit_bonus(&"passive_max_hp", area)
		elif area.is_in_group("addMultiscore"):
			ship.addPassiveMultiscoreBonus()
			_emit_bonus(&"passive_multiscore", area)
		elif area.is_in_group("addSpeed"):
			ship.addPassiveSpeed()
			_emit_bonus(&"passive_speed", area)
		return true

	return false


func _play_bonus_sound(player: AudioStreamPlayer) -> void:
	if player == null or player.stream == null:
		return
	player.stop()
	player.play()


func _emit_bonus(bonus_type: StringName, source: Node) -> void:
	bonus_applied.emit(bonus_type, source)
