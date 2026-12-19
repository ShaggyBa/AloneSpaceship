extends HBoxContainer

const SHIELD_SHEET := preload("res://src/Assets/Sprites/MainShip/effects/BonusEffects/ActiveBonus/iconShieldBonus.png")
const DAMAGE_ICON := preload("res://src/Assets/Sprites/MainShip/effects/BonusEffects/ActiveBonus/DamageBonus.png")

@onready var shield_icon: Control = $ShieldIcon
@onready var damage_icon: Control = $DamageIcon


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_CENTER
	_setup_icons()
	if not RunState.run_reset.is_connected(_on_run_reset):
		RunState.run_reset.connect(_on_run_reset)
	_refresh_from_player()


func _process(_delta: float) -> void:
	_refresh_from_player()


func _setup_icons() -> void:
	var shield_texture := AtlasTexture.new()
	shield_texture.atlas = SHIELD_SHEET
	shield_texture.region = Rect2(8, 0, 61, 57)
	if shield_icon.has_method("set_icon"):
		shield_icon.set_icon(shield_texture)
	if damage_icon.has_method("set_icon"):
		damage_icon.set_icon(DAMAGE_ICON)
	shield_icon.hide_bonus()
	damage_icon.hide_bonus()


func _refresh_from_player() -> void:
	var player := RunState.player
	if player == null or bool(player.get("isDead")):
		shield_icon.hide_bonus()
		damage_icon.hide_bonus()
		return

	_update_timed_icon(
		shield_icon,
		bool(player.get("isInvicibility")),
		player.get("timerDuringShieldBonus") as Timer
	)
	_update_timed_icon(
		damage_icon,
		bool(player.get("isDamageUp")),
		player.get("timerDuringDamageBonus") as Timer
	)


func _update_timed_icon(icon: Control, is_active: bool, timer: Timer) -> void:
	if icon == null:
		return
	if not is_active or timer == null or timer.is_stopped() or timer.wait_time <= 0.0:
		icon.hide_bonus()
		return
	icon.show_bonus(timer.time_left / timer.wait_time)


func _on_run_reset() -> void:
	shield_icon.hide_bonus()
	damage_icon.hide_bonus()
