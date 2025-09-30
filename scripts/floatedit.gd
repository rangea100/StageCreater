@tool
extends LineEdit
class_name FloatEdit

# インスペクターで設定可能な最小値・最大値
@export var min_value: float = -100.0
@export var max_value: float = 100.0

func _ready():
	# text_changed シグナル接続
	text_changed.connect(_on_text_changed)

func _on_text_changed(new_text: String) -> void:
	if new_text == "":
		return
	# 不正な文字を除去
	var filtered = filter_float(new_text)
	if filtered != new_text:
		text = filtered
		caret_column = text.length()
	
	# 範囲内にクリップ
	var f = get_value()
	if f < min_value:
		text = str(min_value)
		caret_column = text.length()
	elif f > max_value:
		text = str(max_value)
		caret_column = text.length()

# floatに変換可能な文字列だけ残す
func filter_float(s: String) -> String:
	var result = ""
	var dot_used = false
	for c in s:
		if c.is_valid_int():
			result += c
		elif c == "." and not dot_used:
			result += c
			dot_used = true
		elif c == "-" and result == "":
			result += c
	return result

# float値として取得
func get_value() -> float:
	if text == "" or text == "-":
		return min_value
	return clamp(text.to_float(), min_value, max_value)
