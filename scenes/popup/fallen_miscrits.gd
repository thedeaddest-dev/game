extends PopupMain
class_name FallenMiscrits

func _ready() -> void :
    for id in Server.Player.team:
        var miscrit = Server.Player.miscrits[id]
        var avatar: MiscritAvatar = load("res://scenes/common_ui/miscrit_avatar.tscn").instantiate()
        avatar.show_rating = false
        avatar.large = true
        %miscrits.add_child(avatar)
        avatar.setup(miscrit)
    super._ready()


func _on_close_button_pressed() -> void :
    super._on_exit_pressed()


func _on_continue_pressed() -> void :
    super._on_exit_pressed()
