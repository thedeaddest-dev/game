@tool
extends TextureRect

@onready var border_texture: TextureRect = $border
@export var element: String = "Fire"
@export var border: bool = true


func _ready():
    update()


func update():
    border_texture.visible = border
    texture = load("res://assets/scenes/common/elements/large/" + element.to_lower() + ".png")
