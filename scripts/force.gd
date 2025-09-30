@tool
extends VBoxContainer

@onready var spinbox_x: SpinBox =$X/SpainBox
@onready var spinbox_y: SpinBox = $Y/SpainBox
@onready var spinbox_angle: SpinBox = $Rotation/SpainBox
@onready var fixed_angled: CheckBox = $fixed_angle

var fixed_angle: bool = false
var x_value: float = 0
var y_value: float = 0
var angle_deg: float = 0
var length: float = 0 # 初期の斜辺の大きさ
var updating: bool = false # 無限ループ防止フラグ
var vecter_0:bool = true
func _ready():
	spinbox_x.min_value = -1e9
	spinbox_x.max_value = 1e9
	spinbox_y.min_value = -1e9
	spinbox_y.max_value = 1e9
	spinbox_angle.share($Rotation/HSlider)
	# 初期値設定
	spinbox_x.value = x_value
	spinbox_y.value = y_value
	spinbox_angle.value = angle_deg
	if x_value == 0 and y_value == 0:
		$"../start/force".rotation = deg_to_rad(90)
		call_deferred("rotate_editable",false)
	else:
		$"../start/force".rotation = deg_to_rad(angle_deg)
		call_deferred("rotate_editable",true)
	# シグナル接続
	spinbox_x.value_changed.connect(_on_x_changed)
	spinbox_y.value_changed.connect(_on_y_changed)
	spinbox_angle.value_changed.connect(_on_angle_changed)
	fixed_angled.toggled.connect(_set_fixed_angle)
	_update_spinboxes()

func _set_fixed_angle(val: bool) -> void:
	fixed_angle = val
	spinbox_angle.editable = not fixed_angle
	$Rotation/HSlider.editable = not fixed_angle
	if fixed_angle:
		if angle_deg == 90 or angle_deg == -90:
			$X/SpainBox.editable = false
			$Y/SpainBox.editable = true
		elif angle_deg == 180 or angle_deg == 0 or angle_deg == -180:
			$X/SpainBox.editable = true
			$Y/SpainBox.editable = false
		else:
			pass
	else:
		$X/SpainBox.editable = true
		$Y/SpainBox.editable = true
		
func _on_x_changed(v: float) -> void:
	if updating: return
	updating = true
	x_value = v

	if fixed_angle:
		var rad = deg_to_rad(angle_deg)

		# 符号補正
		if cos(rad) < 0:
			x_value = -abs(x_value)
		else:
			x_value = abs(x_value)

		# Y を角度に合わせて計算（Y方向反転）
		y_value = x_value * tan(rad)
		spinbox_x.value = x_value
		spinbox_y.value = y_value
	else:
		# fixed_angle が false の場合は角度を計算して更新
		angle_deg = rad_to_deg(atan2(y_value, x_value))
		spinbox_angle.value = angle_deg

	if x_value == 0 and y_value == 0:
		$"../start/force".rotation = deg_to_rad(90)
		rotate_editable(false)
	else:
		$"../start/force".rotation = deg_to_rad(angle_deg)
		rotate_editable(true)
	updating = false

func _on_y_changed(v: float) -> void:
	if updating: return
	updating = true
	y_value = v

	if fixed_angle:
		var rad = deg_to_rad(angle_deg)

		# 符号補正
		if sin(rad) < 0:
			y_value = -abs(y_value)
		else:
			y_value = abs(y_value)

		# X を角度に合わせて計算（Y方向反転）
		x_value = y_value / tan(rad)
		spinbox_x.value = x_value
		spinbox_y.value = y_value
	else:
		# fixed_angle が false の場合は角度を計算して更新
		angle_deg = rad_to_deg(atan2(y_value, x_value))
		spinbox_angle.value = angle_deg

	if x_value == 0 and y_value == 0:
		$"../start/force".rotation = deg_to_rad(90)
		rotate_editable(false)
	else:
		$"../start/force".rotation = deg_to_rad(angle_deg)
		rotate_editable(true)
	updating = false

func _on_angle_changed(v: float) -> void:
	if updating: return
	updating = true
	angle_deg = v
	if x_value == 0 and y_value == 0:
		$"../start/force".rotation = deg_to_rad(90)
	else:
		$"../start/force".rotation = deg_to_rad(angle_deg)
	if not fixed_angle:
		var rad = deg_to_rad(angle_deg)
		var length = sqrt(x_value * x_value + y_value * y_value)
		# Y方向反転
		x_value = length * cos(rad)
		y_value = length * sin(rad)
		spinbox_x.value = x_value
		spinbox_y.value = y_value
	updating = false

func _update_spinboxes():
	spinbox_x.value = x_value
	spinbox_y.value = y_value
	spinbox_angle.value = angle_deg
	spinbox_angle.editable = not fixed_angle
	$Rotation/HSlider.editable = not fixed_angle

func _update_angle():
	angle_deg = rad_to_deg(atan2(-y_value, x_value))
	spinbox_angle.value = angle_deg

func set_pos(pos:Vector2)->void:
	spinbox_x.value = pos.x
	spinbox_y.value = pos.y
func get_pos()->Vector2:
	return Vector2(spinbox_x.value,spinbox_y.value)

func rotate_editable(value:bool) -> void:
	$fixed_angle.disabled = !value
	if fixed_angle == false:
		$Rotation/SpainBox.editable = value
		$Rotation/HSlider.editable = value
