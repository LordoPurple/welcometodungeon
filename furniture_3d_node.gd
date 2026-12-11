extends Node3D

@onready var cam_point : Node3D = %CameraSet

func get_camera_point() -> Node3D:
	return cam_point
