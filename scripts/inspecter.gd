@tool
extends VBoxContainer
class_name Inspecter

@export var use_rotation:bool = true:
	set(value):
		use_rotation = value
		$Rotation.visible = value
@export var use_size:bool = false:
	set(value):
		use_size = value
		$SizeX.visible = value
		$SizeY.visible = value
@export var title:String:
	set(value):
		title = value
		$Label.text = value

func _ready() -> void:
	$Rotation/SpainBox.share($Rotation/HSlider)
func spinx_get() -> SpinBox:
	return $X/SpainBox
func spiny_get() -> SpinBox:
	return $Y/SpainBox
func rotate_get() -> SpinBox:
	return $Rotation/SpainBox
func sizex_get() -> SpinBox:
	return $SizeX/SpainBox
func sizey_get() -> SpinBox:
	return $SizeY/SpainBox
func set_pos(pos:Vector2) -> void:
	$X/SpainBox.value = pos.x
	$Y/SpainBox.value = pos.y
func get_pos() -> Vector2:
	return Vector2($X/SpainBox.value,$Y/SpainBox.value )
func set_size_co(size:Vector2) ->void:
	$SizeX/SpainBox.value = size.x
	$SizeY/SpainBox.value = size.y
func get_size_co() -> Vector2:
	return Vector2($SizeX/SpainBox.value,$SizeY/SpainBox.value)
