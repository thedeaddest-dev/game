extends Control
class_name SoundSettings

func _ready():
    for child in %container.get_children():
        child.button_pressed = !Settings.settings.get(child.name, false)
        child.pressed.connect(setting_changed.bind(child))
    %volume_slider.value = Settings.settings.get("volume", 1) * 100
    %volume_sfx_slider.value = Settings.settings.get("volume_sfx", 1) * 100

func setting_changed(node: Node):
    var setting_name = node.name
    var _value = node.button_pressed
    Settings.add_setting(setting_name, !_value)


func _on_save_pressed() -> void :
    owner._on_exit_pressed()


func _on_volume_slider_drag_ended(_value_changed: bool) -> void :
    Settings.set_volume( %volume_slider.value / 100)


func _on_volume_sfx_slider_drag_ended(value_changed: bool) -> void :
    Settings.set_volume_sfx( %volume_sfx_slider.value / 100)
    pass
