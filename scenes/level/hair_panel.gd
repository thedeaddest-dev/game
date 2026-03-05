extends NinePatchRect
class_name HairPanel

@onready var back_hair: Sprite2D = %backhair
@onready var front_hair: Sprite2D = %fronthair
@onready var body: Sprite2D = %body
@onready var head: Sprite2D = %head
@onready var arm: Sprite2D = %arm

var hair: String
var selected: bool = false

signal panel_pressed(type: String, variant: String)


func setup(_hair: String, gender: String) -> void :
    hair = _hair
    head.texture = load("res://assets/scenes/level/%sBaseHeadMaker.png" % gender.to_pascal_case())
    body.texture = load("res://assets/scenes/level/%sBaseBodyMaker.png" % gender.to_pascal_case())
    arm.texture = load("res://assets/scenes/level/%sBaseBodyMaker.png" % gender.to_pascal_case())

    var hair_texture = load("res://assets/scenes/level/maker/%s/hair/%s.png" % [gender, hair])
    back_hair.texture = hair_texture
    back_hair.region_enabled = true
    back_hair.region_rect = Rect2(0, 0, hair_texture.get_width() * 0.5, hair_texture.get_height())

    front_hair.texture = hair_texture
    front_hair.region_enabled = true
    front_hair.region_rect = Rect2(
        hair_texture.get_width() * 0.5, 0, hair_texture.get_width() * 0.5, hair_texture.get_height()
    )
    var hair_x = 39 - (hair_texture.get_width() * 0.25)

    if gender == "male":
        head.position = Vector2(22, 8)
        body.position = Vector2(-50, -10)
        arm.position = Vector2(-50, -10)
        var hair_y = 30 - (hair_texture.get_height() * 0.5)
        back_hair.position = Vector2(hair_x, hair_y)
        front_hair.position = Vector2(hair_x, hair_y)
    else:
        head.position = Vector2(24, 13)
        body.position = Vector2(-54, 0)
        arm.position = Vector2(-54, 0)
        var hair_y = 34 - (hair_texture.get_height() * 0.5)
        back_hair.position = Vector2(hair_x, hair_y)
        front_hair.position = Vector2(hair_x, hair_y)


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
        panel_pressed.emit("hair", hair)
