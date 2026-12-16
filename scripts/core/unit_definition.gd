extends Resource
class_name TWTUnitDefinition

@export var unit_id: String = ""
@export var display_name: String = ""
@export_range(1, 5) var cost: int = 1
@export var max_health: int = 100
@export var attack_damage: int = 10
@export_range(1, 10) var attack_range: int = 1
@export_range(0.1, 5.0) var attack_speed: float = 1.0
@export var ability_id: String = ""