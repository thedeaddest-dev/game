extends TextureButton
class_name DefaultChanger

var tween: Tween


func _ready():
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    button_down.connect(_on_pressed)
    button_up.connect(_on_released)
    pivot_offset = size / 2
    mouse_entered.connect(_on_hover)
    mouse_exited.connect(_on_hover_exit)


func _on_pressed():
    if tween:
        tween.kill()
    tween = create_tween()
    tween.tween_property(self, "scale", Vector2(0.95, 0.95), 0.1)


func _on_released():
    if tween:
        tween.kill()
    tween = create_tween()
    tween.tween_property(self, "scale", Vector2.ONE, 0.1)


func _on_hover():
    if tween:
        tween.kill()
    tween = create_tween()
    tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)


func _on_hover_exit():
    if tween:
        tween.kill()
    tween = create_tween()
    tween.tween_property(self, "scale", Vector2.ONE, 0.1)
