@tool
extends DefaultTextureButton
class_name BattleTab

@export var selected: bool = false
@export var btn_name: String = "Abilities"

var selected_img = load("res://assets/scenes/battle/FightActionTabSelected.png")
var unselected_img = load("res://assets/scenes/battle/FightActionTabUnselected.png")


func _ready():
    no_flip = true
    super._ready()
    texture_normal = selected_img if selected else unselected_img
    %text.text = btn_name


func toggle(_selected: bool):
    selected = _selected
    texture_normal = selected_img if selected else unselected_img
