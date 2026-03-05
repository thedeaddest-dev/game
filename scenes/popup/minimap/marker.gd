extends TextureButton

@export var area: int
@export var location: String

func _on_pressed() -> void :
    var location_capturable_info = load("res://scenes/popup/location_capturable_info.tscn").instantiate()
    UiManager.add_node_to_ui(location_capturable_info)
    location_capturable_info.setup(location, area)
