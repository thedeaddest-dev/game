extends Button
class_name RandomArenaMiscrit

@export var stage: String = "ban"

var miscrit: Miscrit

func setup(id: int):
    miscrit = Server.MiscritDict[id]
    %rarity.visible = true
    %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.rarity)
    HttpService.load_miscrit( %avatar, "texture", miscrit, 3, "avatars")

func select():
    %selected.visible = ! %selected.visible

func ban():
    %cross.visible = true
    %selected.visible = true
    mouse_default_cursor_shape = Control.CURSOR_ARROW
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_mouse_entered() -> void :
    modulate = Color(1.2, 1.2, 1.2)
    if stage == "ban":
        UiManager.spawn_tooltip("Click to ban %s" % miscrit.get_display_name(0))
    elif stage == "pick":
        UiManager.spawn_tooltip("Click to pick %s" % miscrit.get_display_name(0))
    if ! %selected.visible:
        SoundManager.play_once("ui/button_roll")


func _on_mouse_exited() -> void :
    modulate = Color(1.0, 1.0, 1.0)
    UiManager.delete_tooltip()

func _on_button_down():
    if ! %selected.visible:
        SoundManager.play_once("ui/button_click")
