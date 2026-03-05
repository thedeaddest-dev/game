extends Control
class_name PopupMain


func _ready() -> void :
    UiManager.animate_ui_scene_appear( %popup)


func _enter_tree() -> void :
    SoundManager.play_once("ui/menu_expand")


func _on_exit_pressed() -> void :
    UiManager.release_all_inputs_block()
    SoundManager.play_once("ui/menu_contract")
    await UiManager.animate_ui_scene_disappear( %popup)
    queue_free()
