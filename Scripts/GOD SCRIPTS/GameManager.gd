extends Node

var stored_scenes: Dictionary = {}

var current_scene: Node
var current_scene_path: String = ""

func _ready() -> void:
	PlayerManager.assign_player_name("Edwin")
	current_scene = get_tree().current_scene

	if current_scene:
		current_scene_path = current_scene.scene_file_path

func change_scene(scene_path: String) -> void:
	var target_path: String = ScenePaths.Scene(scene_path)

	if target_path == current_scene_path:
		return

	print("Swapping to ", target_path)

	# Remove the current scene
	if current_scene:
		if current_scene_path == ScenePaths.Scene("DUNGEON_REPLAY"):
			current_scene.queue_free()
		else:
			current_scene.get_parent().remove_child(current_scene)
			stored_scenes[current_scene_path] = current_scene

	# Retrieve the scene if it was already loaded
	if stored_scenes.has(target_path):
		current_scene = stored_scenes[target_path]
	else:
		var scene_resource: PackedScene = load(target_path)
		current_scene = scene_resource.instantiate()

	# Add the scene back to the tree
	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene

	current_scene_path = target_path
