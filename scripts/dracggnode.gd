@tool
extends Control
class_name DraggNode

@export var inspecter:Inspecter
@export var min_pos: Vector2 = Vector2.ZERO
@export var max_pos: Vector2 = Vector2(1152, 648)
var spin_x:SpinBox
var spin_y:SpinBox
var size_x:SpinBox
var size_y:SpinBox
var rotate_drug:SpinBox
var dragging :bool= false
var drag_offset :Vector2= Vector2.ZERO
var highlight := false
func _ready():
	position = min_pos
	mouse_filter = Control.MOUSE_FILTER_STOP
	_set_all_children_ignore(self)
	var rect_size = size
	spin_x = inspecter.spinx_get()
	spin_y = inspecter.spiny_get()
	size_x = inspecter.sizex_get()
	size_y = inspecter.sizey_get()
	rotate_drug = inspecter.rotate_get()
	spin_x.max_value = max_pos.x - rect_size.x/2
	spin_x.min_value = min_pos.x + rect_size.x/2
	spin_y.max_value = max_pos.y - rect_size.y/2
	spin_y.min_value = min_pos.y + rect_size.y/2
	spin_x.value_changed.connect(_on_spinx_changed)
	spin_y.value_changed.connect(_on_spiny_changed)
	size_x.value_changed.connect(_on_sizex_changed)
	size_y.value_changed.connect(_on_sizey_changed)
	rotate_drug.value_changed.connect(_on_rotate_changed)
	mouse_entered.connect(func(): highlight = true; queue_redraw())
	mouse_exited.connect(func(): highlight = false; queue_redraw())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = position - get_parent().get_local_mouse_position()
		else:
			dragging = false
			_update_spinbox_position()
	elif event is InputEventMouseMotion and dragging:
		var new_local_pos = get_parent().get_local_mouse_position() + drag_offset

		# 制限
		var rect_size = size
		new_local_pos.x = clamp(new_local_pos.x, min_pos.x, max_pos.x - rect_size.x/2)
		new_local_pos.y = clamp(new_local_pos.y, min_pos.y, max_pos.y - rect_size.y/2)

		# ローカル座標で移動
		position = new_local_pos

		# SpinBox 更新
		_update_spinbox_position()

func _update_spinbox_position():
	if spin_x and spin_y:
		spin_x.max_value = max_pos.x - size.x/2
		spin_x.min_value = min_pos.x + size.x/2
		spin_y.max_value = max_pos.y - size.y/2
		spin_y.min_value = min_pos.y + size.y/2
		spin_x.value = position.x + size.x/2
		spin_y.value = position.y + size.y/2

func _set_all_children_ignore(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_all_children_ignore(child)
func _on_spinx_changed(value:float)-> void:
	if dragging:
		pass
	else:
		position.x =value - size.x/2
func _on_spiny_changed(value:float)-> void:
	if dragging:
		pass
	else:
		position.y =value - size.y/2
func _on_rotate_changed(value:float)-> void:
	rotation = deg_to_rad(value)

func _draw():
	if highlight:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.45,0.65,1.0), false, 5)
func _on_sizex_changed(value:float) -> void:
	if inspecter.use_size:
		size.x = value
		_update_spinbox_position()
	else:
		pass
func _on_sizey_changed(value:float) -> void:
	if inspecter.use_size:
		size.y = value
		_update_spinbox_position()
	else:
		pass
