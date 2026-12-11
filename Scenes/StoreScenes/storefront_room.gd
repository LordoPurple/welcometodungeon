extends Node3D

var topdown_to_3D_unit : float = 0.5

func floor_and_ceiling_size(newsize:Vector2)->void:
	%floor.scale = Vector3(newsize.x*topdown_to_3D_unit,0.03,newsize.y*topdown_to_3D_unit)
	%ceiling.scale = Vector3(newsize.x*topdown_to_3D_unit,0.03,newsize.y*topdown_to_3D_unit)
	%wallLeft.scale = Vector3(0.08,2,newsize.y*topdown_to_3D_unit)
	%wallRight.scale = Vector3(0.08,2,newsize.y*topdown_to_3D_unit)
	%wallFront.scale = Vector3(0.08,2,newsize.x*topdown_to_3D_unit)
	%wallBack.scale = Vector3(0.08,2,newsize.x*topdown_to_3D_unit)
	%floor.position = Vector3((newsize.x * topdown_to_3D_unit) / 2 - 0.25,.25,(newsize.y * topdown_to_3D_unit) / 2 - 0.25)
	%ceiling.position = Vector3((newsize.x * topdown_to_3D_unit) / 2 - 0.25,2.25,(newsize.y * topdown_to_3D_unit) / 2 - 0.25)
	%wallRight.position = Vector3(newsize.x * topdown_to_3D_unit - 0.25,1.25,(newsize.y * topdown_to_3D_unit) / 2 - 0.25)

	%wallLeft.position = Vector3(-0.25,1.25,(newsize.y * topdown_to_3D_unit) / 2 - 0.25)

	%wallFront.position = Vector3((newsize.x * topdown_to_3D_unit) / 2 - 0.25,1.25,-0.25)

	%wallBack.position = Vector3((newsize.x * topdown_to_3D_unit) / 2 - 0.25,1.25,newsize.y * topdown_to_3D_unit - 0.25)
