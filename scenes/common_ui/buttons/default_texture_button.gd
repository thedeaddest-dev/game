extends TextureButton
class_name DefaultTextureButton

@export var tooltip: String
@export var no_flip: bool = false

var image: bool = false
var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)

var normal_texture
var down_texture
var tween: Tween:
    set(value):
        tween = value


func _ready():
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    modulate = normal_modulate

    normal_texture = texture_normal
    var down_image = normal_texture.get_image()
    down_image.flip_y()
    down_texture = ImageTexture.create_from_image(down_image)

    connect("mouse_entered", _on_mouse_entered)
    connect("mouse_exited", _on_mouse_exited)

    if not no_flip:
        connect("button_down", _on_button_down)
        connect("button_up", _on_button_up)


func disable():
    disabled = true
    mouse_default_cursor_shape = Control.CURSOR_ARROW
    modulate = Color(0.7, 0.7, 0.7)


func enable():
    disabled = false
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    modulate = Color(1, 1, 1, 1)


func _on_button_down():
    if not image:
        SoundManager.play_once("ui/button_click")
    else:
        SoundManager.play_once("ui/train_select")
    texture_normal = down_texture
    for node in get_children():
        if node.name == "teleport":
            continue
        node.position.y += 1


func _on_button_up():
    texture_normal = normal_texture
    for node in get_children():
        if node.name == "teleport":
            continue
        node.position.y -= 1


func _on_mouse_entered() -> void :
    SoundManager.play_once("ui/button_roll")
    if not disabled:
        modulate = Color(1.2, 1.2, 1.2)
    if tooltip:
        UiManager.spawn_tooltip(tooltip)


func _on_mouse_exited() -> void :
    if not disabled:
        modulate = Color(1, 1, 1)
    if tooltip:
        UiManager.delete_tooltip()


func start_flashing():
    stop_flashing()
    tween = create_tween().set_loops()
    tween.tween_property(self, "modulate", Color(1.7, 1.7, 1.7, 1.0), 0)
    tween.tween_property(self, "modulate", Color.WHITE, 1.0)


func stop_flashing():
    if tween:
        tween.kill()
    modulate = Color.WHITE
    tween = null
