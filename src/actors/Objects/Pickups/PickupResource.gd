extends Resource
class_name PickupResource

@export var id: StringName
@export var display_name: String = ""
@export_enum("active", "passive") var kind: String = "passive"
@export var effect: StringName
@export var value: float = 0.0
@export var duration: float = 0.0
@export var icon: Texture2D
