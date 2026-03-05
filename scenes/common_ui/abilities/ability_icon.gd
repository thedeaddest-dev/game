extends TextureRect

@onready var border_texture: TextureRect = $border
@export var ability_type: String = "Physical"
@export var border: bool = true


func _ready():
    update()


func update():
    border_texture.visible = border
    texture = load("res://assets/scenes/common/elements/large/" + ability_type.to_lower() + ".png")
