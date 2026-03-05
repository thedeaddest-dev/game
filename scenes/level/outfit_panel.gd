extends NinePatchRect
class_name OutfitPanel

@onready var body: Sprite2D = %body
@onready var outfit: Sprite2D = %outfit
@onready var head: Sprite2D = %head
@onready var arm: Sprite2D = %arm
@onready var armoutfit: Sprite2D = %armoutfit

var selected: bool = false
var outfit_name: String
signal panel_pressed(type: String, variant: Color)


func setup(gender: String, _outfit_name: String):
    outfit_name = _outfit_name
    head.texture = load("res://assets/scenes/level/%sBaseHeadMaker.png" % gender.to_pascal_case())
    body.texture = load("res://assets/scenes/level/%sBaseBodyMaker.png" % gender.to_pascal_case())
    arm.texture = load("res://assets/scenes/level/%sBaseBodyMaker.png" % gender.to_pascal_case())

    outfit.texture = load("res://assets/scenes/level/maker/%s/body/%s.png" % [gender, outfit_name])
    armoutfit.texture = load(
        "res://assets/scenes/level/maker/%s/body/%s.png" % [gender, outfit_name]
    )

    if gender == "male":
        body.position = Vector2(-11, 2)
        head.position = Vector2(70, 14)
    else:
        body.position = Vector2(-16, 8)
        head.position = Vector2(78, 15)


func change_skin(color: Color):
    body.self_modulate = color
    arm.self_modulate = color
    head.self_modulate = color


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
        panel_pressed.emit("outfit", outfit_name)
