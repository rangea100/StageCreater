@tool
extends Control
@onready var start: DraggNode = $start
@onready var cover: Control = $goal/cover
@onready var gravity: SpinBox = $Physics/VBoxContainer/Gravity/SpinBox
@onready var friction: SpinBox = $Physics/VBoxContainer/Friction/SpinBox
@onready var bounce: SpinBox = $Physics/VBoxContainer/Bounce/SpinBox
var overwrite:bool = false
var current_stage: StageObject
var goal_guard:bool
var plugin_ref: EditorPlugin = null
var auto_set:bool = true
# リソースをロード
func load_stage(path: String):
	var res = load(path)
	if res is StageObject:
		current_stage = res
		if current_stage and current_stage.resource_path != "":
			$Control/Label.text = current_stage.resource_path.get_file().get_basename()
		_apply_stage_data()
func _apply_stage_data():
	if not current_stage:
		return
	if auto_set:load_variable(current_stage)
	overwrite = true
var saveresource:StageObject
func save_stage():
	if overwrite:
		saveresource = current_stage
	else:
		saveresource = StageObject.new()
	save_variable(saveresource)
	if overwrite:
		ResourceSaver.save(saveresource, saveresource.resource_path)
		print("ステージを上書き保存しました:", saveresource.resource_path)
	else:
		var fd = EditorFileDialog.new()
		fd.file_mode = EditorFileDialog.FILE_MODE_SAVE_FILE
		fd.title = "リソースを保存"
		fd.add_filter("*.tres ; StageObject Resource")
		fd.file_selected.connect(save_stage_dialog)
		add_child(fd)
		fd.popup_centered()
func save_stage_dialog(path:String):
	saveresource.resource_path = path
	ResourceSaver.save(saveresource,path)
	print("ステージを新規保存しました:", saveresource.resource_path)
	current_stage = saveresource
	overwrite = true
	saveresource = null

func _ready():
	custom_minimum_size = Vector2(1152, 648)
	# サイズ変更を親に追従させたくない場合は Size Flags を None に
	size_flags_horizontal = 0
	size_flags_vertical = 0
	$time/SpinBox.share($time/HSlider)
	$Physics/VBoxContainer/Gravity/SpinBox.share($Physics/VBoxContainer/Gravity/HSlider)
	$Physics/VBoxContainer/Friction/SpinBox.share($Physics/VBoxContainer/Friction/HSlider)
	$Physics/VBoxContainer/Bounce/SpinBox.share($Physics/VBoxContainer/Bounce/HSlider)
	call_deferred("_reset")

func _process(delta: float) -> void:
	if overwrite:
		if current_stage and current_stage.resource_path != "":
			$Control/Label.text = current_stage.resource_path.get_file().get_basename()
		else:
			$Control/Label.text = "パスエラー"
	else:
		$Control/Label.text = "未選択"


func _on_check_button_toggled(toggled_on: bool) -> void:
	cover.visible = toggled_on
	goal_guard = toggled_on



func _on_select_button_pressed() -> void:
	var fd = EditorFileDialog.new()
	fd.file_mode = EditorFileDialog.FILE_MODE_OPEN_FILE
	fd.add_filter("*.tres ; StageObject Resource")
	fd.file_selected.connect(load_stage)
	add_child(fd)
	fd.popup_centered()


func _on_bar_toggled(toggled_on: bool) -> void:
	$goal/Bar.visible = toggled_on


func _on_gate_check_button_toggled(toggled_on: bool) -> void:
	$gate/gate_inspecter.visible = toggled_on
	$goal/gategurd.visible = toggled_on
	$gate_key.visible = toggled_on


func _on_bumper_check_button_toggled(toggled_on: bool) -> void:
	$Bumper/bumper_inspecter.visible = toggled_on
	$bumper.visible = toggled_on

func _reset() -> void:
	var default:StageObject = StageObject.new()
	load_variable(default)



func _on_delete_resouse_pressed() -> void:
	current_stage = null
	overwrite = false


func _on_test_pressed() -> void:
	if plugin_ref:
		var test_load:StageObject = StageObject.new()
		save_variable(test_load)
		var pat = "res://addons/StageCreater/test_data/デバックん.tres"
		ResourceSaver.save(test_load,pat)
		plugin_ref._test_play()


func save_variable(stage:StageObject) -> void:
	#----------- ここに追加する ------------------------
	stage.Start_pos = $start_inspecter.get_pos()
	stage.Goal_pos = $goal_inspecter.get_pos()
	stage.GoalGuard = goal_guard
	stage.GoalBar = $goal_inspecter/Bar.button_pressed
	stage.Jikan = $time/SpinBox.value
	stage.gravity = gravity.value
	stage.friction = friction.value
	stage.bounce = bounce.value
	stage.Gate = $gate/CheckButton.button_pressed
	stage.Gate_pos = $gate/gate_inspecter.get_pos()
	stage.Gate_size = $gate/gate_inspecter.get_size_co()
	stage.Bumper = $Bumper/CheckButton.button_pressed
	stage.Bumper_Pos = $Bumper/bumper_inspecter.get_pos()
	stage.bar_pos = $bar_inspecter.get_pos()
	stage.Force = $force.get_pos()
	#--------------------------------------------------------------

func load_variable(stage:StageObject) -> void:
	#--------------- ここに追加 -----------------------------------
	$start_inspecter.set_pos(stage.Start_pos)
	$goal_inspecter.set_pos(stage.Goal_pos)
	$goal_inspecter/Gurad.button_pressed = stage.GoalGuard
	$goal_inspecter/Bar.button_pressed = stage.GoalBar
	$time/SpinBox.value = stage.Jikan
	gravity.value = stage.gravity
	bounce.value = stage.bounce
	friction.value = stage.friction
	$gate/CheckButton.button_pressed = stage.Gate
	$gate/gate_inspecter.set_pos(stage.Gate_pos)
	$gate/gate_inspecter.set_size_co(stage.Gate_size)
	$Bumper/CheckButton.button_pressed = stage.Bumper
	$Bumper/bumper_inspecter.set_pos(stage.Bumper_Pos)
	$bar_inspecter.set_pos(stage.bar_pos)
	$force.set_pos(stage.Force)
	#--------------------------------------------------------------


func _on_auto_set_toggled(toggled_on: bool) -> void:
	auto_set = toggled_on
