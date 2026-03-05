extends PopupMain
class_name Spectate

func _on_join_pressed() -> void :
    var match_id = %id_input.text
    UiManager.spawn_battle(match_id, true)


func _on_close_pressed() -> void :
    super._on_exit_pressed()
