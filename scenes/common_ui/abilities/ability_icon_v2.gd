@tool
extends TextureRect
class_name AbilityIconV2

@export var ability_type: String = "Fire"

@onready var ability: TextureRect = $ability

func _ready():
    setup(ability_type)


func setup(type: String):
    ability_type = type
    ability.texture = load("res://assets/scenes/common/elements/large/" + ability_type.to_lower() + ".png")
