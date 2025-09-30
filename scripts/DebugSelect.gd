extends Node

func _ready() -> void:
	var test:Resource = preload("res://addons/StageCreater/test_data/デバックん.tres")
	StageManager.Stages = test
