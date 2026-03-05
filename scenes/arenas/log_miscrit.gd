extends NinePatchRect
class_name LogMiscrit

var miscrit: Miscrit

func setup(id: int):
    %miscrit.texture = null
    miscrit = Server.MiscritDict[int(id)]
    HttpService.load_miscrit( %miscrit, "texture", miscrit, 3, "avatars")


func _on_mouse_entered() -> void :
    modulate = Color(1.2, 1.2, 1.2)
    UiManager.spawn_tooltip(miscrit.get_display_name(3))


func _on_mouse_exited() -> void :
    modulate = Color.WHITE
    UiManager.delete_tooltip()
