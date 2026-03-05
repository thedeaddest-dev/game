extends DefaultTextureButton


func _on_pressed() -> void :
    Ui.finish_tutorial_step()
    Notifications.show_blocking_popup(load("res://scenes/train/train.tscn").instantiate())


func _on_button_down():
    super._on_button_down()


func _on_button_up():
    super._on_button_up()
