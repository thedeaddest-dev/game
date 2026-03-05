extends NinePatchRect
class_name SkinPanel

@onready var body: Sprite2D = %body
@onready var head: Sprite2D = %head
@onready var arm: Sprite2D = %arm

var selected: bool = false
var color: Color
signal panel_pressed(type: String, variant: Color)


func setup(_color: Color, gender: String) -> void :
    color = _color
    head.texture = load("res://assets/scenes/level/%sBaseHeadMaker.png" % gender.to_pascal_case())
    body.texture = load("res://assets/scenes/level/%sBaseBodyMaker.png" % gender.to_pascal_case())
    arm.texture = load("res://assets/scenes/level/%sBaseBodyMaker.png" % gender.to_pascal_case())

    head.self_modulate = color
    body.self_modulate = color
    arm.self_modulate = color

    if gender == "male":
        head.position = Vector2(22, 8)
        body.position = Vector2(-50, -10)
        arm.position = Vector2(-50, -10)
    else:
        head.position = Vector2(24, 13)
        body.position = Vector2(-54, 0)
        arm.position = Vector2(-54, 0)


func select(_selected: bool):
    selected = _selected
    if selected:
        self_modulate = Color(1.5, 0.6, 0.6)
    else:
        self_modulate = Color(1, 1, 1)


func _on_mouse_entered() -> void :
    if !selected:
        self_modulate = Color(1.3, 1.4, 1.5)


func _on_mouse_exited() -> void :
    if selected:
        self_modulate = Color(1.5, 0.6, 0.6)
    else:
        self_modulate = Color(1, 1, 1)


func _on_gui_input(event: InputEvent) -> void :
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        panel_pressed.emit("skin", color)
