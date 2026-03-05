@tool
extends TextureRect
class_name AbilityIconLarge

@export var ability_type: String = "Fire"
@export var enchant: bool = false

@onready var ability: TextureRect = $ability

var bg = preload("res://assets/scenes/abilities/AbilityButtonElementBG.png")
var enc_bg = preload("res://assets/scenes/abilities/AbilityButtonElementBGOver.png")


func _ready():
    setup(ability_type)


func setup(type: String):
    ability_type = type
    texture = enc_bg if enchant else bg
    ability.texture = load(
        "res://assets/scenes/common/elements/large/" + ability_type.to_lower() + ".png"
    )
