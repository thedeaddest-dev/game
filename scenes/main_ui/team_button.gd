extends DefaultTextureButton


func _on_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/team/team.tscn").instantiate())
