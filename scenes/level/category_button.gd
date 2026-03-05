@tool
extends DefaultButton

@export var selected: bool = false


func _ready() -> void :
    super._ready()
    setup(selected)


func setup(_selected: bool):
    selected = _selected
    %arrow.visible = selected
