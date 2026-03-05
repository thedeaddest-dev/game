extends TextureButton

@onready var touch: Button = $touch

func _ready():
    touch.visible = OS.has_feature("mobile")


func _on_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/common_ui/settings/user_settings.tscn").instantiate())


func _on_touch_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/common_ui/settings/user_settings.tscn").instantiate())
