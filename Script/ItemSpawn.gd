extends Marker3D

@export var item_scene_1: PackedScene
@export var item_scene_2: PackedScene
@export var path_3d: Path3D
@export var conveyor_speed: float = 2.0
@export var spawn_height: float = 0.1

@onready var spawn_timer: Timer = $Timer

var active_followers: Array[PathFollow3D] = []


func _ready() -> void:
	spawn_timer.timeout.connect(_on_timer_timeout)


func _process(delta: float) -> void:
	for i in range(active_followers.size() - 1, -1, -1):
		var follower = active_followers[i]

		# Remove invalid followers
		if not is_instance_valid(follower):
			active_followers.remove_at(i)
			continue

		# Move along the conveyor belt
		follower.progress += conveyor_speed * delta

		# Remove uncollected items at the end
		if follower.progress_ratio >= 1.0:
			follower.queue_free()
			active_followers.remove_at(i)


func _on_timer_timeout() -> void:
	if item_scene_1 == null or item_scene_2 == null or path_3d == null:
		print("Please assign item scenes and Path3D!")
		return

	# Create PathFollow3D
	var follower = PathFollow3D.new()
	follower.loop = false
	follower.rotation_mode = PathFollow3D.ROTATION_Y
	path_3d.add_child(follower)

	# Randomly spawn an item
	var random_scene = [item_scene_1, item_scene_2].pick_random()
	var new_item: RigidBody3D = random_scene.instantiate()

	# Freeze item physics
	new_item.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	new_item.freeze = true

	# Attach item to conveyor path
	follower.add_child(new_item)

	# Adjustable spawn height
	new_item.position = Vector3(0, spawn_height, 0)

	active_followers.append(follower)
