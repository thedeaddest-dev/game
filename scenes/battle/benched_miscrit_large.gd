extends NinePatchRect
class_name BenchedMiscritLarge

@export var show_rating: bool = false
@export var show_xp: bool = true

func setup(miscrit: BattleMiscrit, opp: bool = false):
    %name.text = miscrit.get_name()
    %name.update()

    %avatar.show_rating = show_rating
    %avatar.setup(miscrit, opp)

    %level.text = "%d" % miscrit.level
    %hp_bar.setup(miscrit)
    %xp_bar.setup(miscrit)

    if not show_xp:
        %xp_bar.visible = false
        %hp_bar.position.y = 30
        %name.position.y = 15

func lock():
    mouse_default_cursor_shape = Control.CURSOR_ARROW
    %avatar.lock()


func unlock():
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    %avatar.unlock()


func _on_mouse_entered() -> void :
    if %avatar.locked:
        return
    modulate = Color(1.2, 1.2, 1.2)
    %avatar._on_mouse_entered()

func _on_mouse_exited() -> void :
    modulate = Color(1.0, 1.0, 1.0)
    %avatar._on_mouse_exited()


func _on_gui_input(event: InputEvent) -> void :
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        if %avatar.disabled:
            return
        %avatar._on_pressed()
