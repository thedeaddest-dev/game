@tool
extends Node2D

@export var searchable: bool = true
@export var location: String = ""
@export var area_id: int = 0


func _ready():
    set_process(true)
    if !Engine.is_editor_hint():
        for child in get_children():
            if child.has_node("Label"):
                child.get_node("Label").visible = false

var elapsed = 0.0
func _physics_process(_delta):
    if Engine.is_editor_hint():
        elapsed += _delta
        if elapsed >= 1.0:
            elapsed = 0.0
            for i in range(get_child_count()):
                var child = get_child(i)
                var text = "Index: %d" % [i]
                child.get_node("Label").text = text
                if child.scale.x == -1.0:
                    child.get_node("Label").scale.x = -1.0
                elif child.rotation != 0.0 and child.scale.y == -1.0:
                    child.get_node("Label").scale.x = -1.0
                else:
                    child.get_node("Label").scale.x = 1
