@tool
extends TextureRect
class_name ElementIcon

@onready var border_texture: TextureRect = $border
@export var element: String = "Fire"
@export var border: bool = true
@export var border_modulate: Color = "693d24"
@export var dim: bool = false
@export var large: bool = false

var normal_modulate = Color(1.2, 1.2, 1.2)
var dim_modulate = Color(0.8, 0.8, 0.8)


func _ready():
    update()


func update():
    if dim:
        modulate = dim_modulate
    else:
        modulate = normal_modulate
    border_texture.visible = border
    border_texture.self_modulate = border_modulate

    if not large:
        texture = load("res://assets/scenes/common/elements/" + element.to_lower() + ".png")
    else:
        texture = load("res://assets/scenes/common/elements/large/" + element.to_lower() + ".png")
