@tool
extends EditorPlugin


const MainPanel = preload("res://addons/StageCreater/sceans/stagecreater.tscn")

var main_panel_instance


func _enter_tree():
	main_panel_instance = MainPanel.instantiate()
	main_panel_instance.plugin_ref = self
	# Add the main panel to the editor's main viewport.
	EditorInterface.get_editor_main_screen().add_child(main_panel_instance)
	# Hide the main panel. Very much required.
	_make_visible(false)
	add_autoload_singleton("DebugSelect","res://addons/StageCreater/scripts/DebugSelect.gd")


func _exit_tree():
	remove_autoload_singleton("DebugSelect")
	if main_panel_instance:
		main_panel_instance.queue_free()


func _has_main_screen():
	return true


func _make_visible(visible):
	if main_panel_instance:
		main_panel_instance.visible = visible


func _get_plugin_name():
	return "StageCreater"


func _get_plugin_icon():
	# Must return some kind of Texture for the icon.
	return preload("res://addons/StageCreater/icon.svg")
func _test_play() -> void:
	var scene_path = "res://Scene/game_scene.tscn"
	get_editor_interface().play_custom_scene(scene_path)
