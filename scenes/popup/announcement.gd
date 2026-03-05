extends PopupMain
class_name Announcement

var action: Dictionary

func _ready() -> void :
    pass

func setup(_notif: Variant, data: Dictionary):
    %popup.texture = data.texture
    await get_tree().process_frame
    UiManager.center_node( %popup)
    %close.position = Vector2(data.texture.get_width() - 24, -15)
    %popup.visible = true

    if data.get("action", null):
        action = data["action"]
        %action.visible = true
        %action.text = action.text
        %action.position.x = %action.size.x * -0.5 + data.texture.get_width() / 2;
        %action.position.y = data.texture.get_height() - 5

    UiManager.animate_ui_scene_appear( %popup)


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_action_pressed() -> void :
    match action.type:
        "hyperlink":
            OS.shell_open(action.link)
