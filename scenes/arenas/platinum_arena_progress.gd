extends Control
class_name ArenaProgress

@export var max_value: int
@export var value: int


func setup():
    %progress.value = value
    %progress.max_value = max_value
    %progress_text.text = "%d/%d" % [value, max_value]
