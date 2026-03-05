extends Button
class_name GenderButton

@export var gender: String = "Male"
@onready var child = %NinePatchRect


func _ready() -> void :
    setup()
    toggle()


func setup():
    $icon.texture = load("res://assets/scenes/level/IconGender%s.png" % gender)


func toggle():
    if disabled:
        %icon.modulate.a = 1.0
    else:
        %icon.modulate.a = 0.5


func _on_button_down():
    SoundManager.play_once("ui/button_click")
    child.scale.y *= -1


func _on_button_up():
    child.scale.y *= -1


func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip(tr("ULEVEL_MALE") if gender == "Male" else tr("ULEVEL_FEMALE"))
    SoundManager.play_once("ui/button_roll")
    modulate = Color(1.2, 1.2, 1.2, 1.0)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    modulate = Color(1, 1, 1, 1.0)
