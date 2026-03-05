extends Button
class_name DefaultButton

var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)
var toggled_on: bool = false

@export var no_flip = false
@export var currency: String = ""
@export var tooltip: String = ""
@export var offset: int = 1
@onready var button_text = text
@onready var child = get_node("NinePatchRect")


func _ready():
    await get_tree().process_frame
    child.pivot_offset = child.size / 2
    pivot_offset = size / 2
    if disabled:
        disable()
    else:
        enable()
    connect("mouse_entered", _on_mouse_entered)
    connect("mouse_exited", _on_mouse_exited)
    connect("button_down", _on_button_down)
    connect("button_up", _on_button_up)


func disable():
    disabled = true
    mouse_default_cursor_shape = Control.CURSOR_ARROW
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    modulate = Color(0.7, 0.7, 0.7)


func enable():
    disabled = false
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    mouse_filter = Control.MOUSE_FILTER_STOP
    modulate = Color(1, 1, 1, 1)

func toggle_on():
    modulate = Color(0.5, 0.5, 0.5)
    toggled_on = true

func toggle_off():
    modulate = Color(1.0, 1.0, 1.0)
    toggled_on = false

func toggle_loading():
    disabled = !disabled
    $Spinner.visible = !$Spinner.visible
    if text:
        button_text = text
        text = ""
    else:
        text = button_text
        _on_mouse_exited()


func _on_button_down():
    SoundManager.play_once("ui/button_click")
    if not no_flip:
        child.scale.y *= -1
        for node in get_children():
            if node.name == "NinePatchRect":
                continue
            node.position.y += offset


func _on_button_up():
    if not no_flip:
        child.scale.y *= -1
        for node in get_children():
            if node.name == "NinePatchRect":
                continue
            node.position.y -= offset


func _on_mouse_entered() -> void :
    if currency:
        UiManager.spawn_tooltip(tr("GCURRENT_BALANCE") % Server.Player.get(currency))

    if tooltip:
        UiManager.spawn_tooltip(tooltip)

    if not disabled:
        SoundManager.play_once("ui/button_roll")

    if toggled_on:
        return

    if disabled:
        modulate = Color(0.7, 0.7, 0.7)
    else:
        modulate = Color(1.2, 1.2, 1.2, 1.0)


func _on_mouse_exited() -> void :
    if currency or tooltip:
        UiManager.delete_tooltip()
    if toggled_on:
        return
    modulate = Color(0.7, 0.7, 0.7) if disabled else Color(1.0, 1.0, 1.0)
