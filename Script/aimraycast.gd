extends RayCast3D

@export var highlight_color: Color = Color(1.0, 0.85, 0.1, 0.4)

var current_target: Node3D = null
var highlight_material: StandardMaterial3D

# Store original material overlays
var original_overlays: Dictionary = {}


func _ready() -> void:
	highlight_material = StandardMaterial3D.new()

	highlight_material.transparency = \
		BaseMaterial3D.TRANSPARENCY_ALPHA

	highlight_material.shading_mode = \
		BaseMaterial3D.SHADING_MODE_UNSHADED

	highlight_material.albedo_color = highlight_color


func _physics_process(_delta: float) -> void:
	force_raycast_update()

	var new_target: Node3D = null

	if is_colliding():
		var collider = get_collider()

		if is_instance_valid(collider):
			new_target = find_target(collider as Node)

	# Do not repeatedly apply the same highlight
	if new_target == current_target:
		return

	# Remove previous highlight
	clear_highlight()

	current_target = new_target

	# Apply highlight to new target
	if is_instance_valid(current_target):
		apply_highlight(current_target)


# Find item or container root
func find_target(node: Node) -> Node3D:
	var target := node

	while target != null:
		if target is Node3D:

			if target.is_in_group("AimContainer"):
				return target as Node3D

			if target is RigidBody3D:
				if target.is_in_group("Blue"):
					return target as Node3D

				if target.is_in_group("Red"):
					return target as Node3D

		target = target.get_parent()

	return null


# Highlight all meshes belonging to the target
func apply_highlight(node: Node) -> void:
	if node is MeshInstance3D:
		original_overlays[node] = node.material_overlay
		node.material_overlay = highlight_material

	for child in node.get_children():
		apply_highlight(child)


# Restore original materials
func clear_highlight() -> void:
	for mesh in original_overlays.keys():
		if is_instance_valid(mesh):
			mesh.material_overlay = original_overlays[mesh]

	original_overlays.clear()
	current_target = null


func _exit_tree() -> void:
	clear_highlight()
