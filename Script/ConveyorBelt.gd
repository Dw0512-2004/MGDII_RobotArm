extends CSGPolygon3D

@export var belt_speed: float = 2.0

var belt_material: StandardMaterial3D
var texture_offset: float = 0.0


func _ready() -> void:
	if material is StandardMaterial3D:
		belt_material = material.duplicate() as StandardMaterial3D
		material = belt_material
	else:
		push_warning("Conveyor belt material not found.")


func _process(delta: float) -> void:
	if belt_material == null:
		return

	var repeat_distance: float = max(path_u_distance, 0.001)

	texture_offset = fposmod(
		texture_offset - belt_speed * delta / repeat_distance,
		1.0
	)

	belt_material.uv1_offset.x = texture_offset
