extends Control
class_name DisplaySettings

func _ready():
    if OS.has_feature("mobile"):
        %fullscreen.visible = false

    for child in %container.get_children():
        if "container" in child.name: continue
        child.button_pressed = Settings.settings.get(child.name, false)
        child.pressed.connect(setting_changed.bind(child))

    %ui_slider.value = Settings.settings.get("ui_zoom", 0.8)
    set_fps_limit_button_text(Settings.settings.get("fps_limit", "Unlimited"))
    connect_language_buttons()

func setting_changed(node: Node):
    var setting_name = node.name
    var _value = node.button_pressed
    Settings.add_setting(setting_name, _value)


func _on_ui_slider_drag_ended(_value_changed: bool) -> void :
    Settings.update_viewport_scale( %ui_slider.value)
    Settings.add_setting("ui_zoom", %ui_slider.value)

func _on_fps_button_pressed() -> void :
    var options: Array = ["30", "60", "120", "Unlimited"]
    var next_index: int = (options.find( %fps_button.text) + 1) if %fps_button.text != options[-1] else 0
    set_fps_limit_button_text(options[next_index])
    Settings.add_setting("fps_limit", options[next_index])

func set_fps_limit_button_text(fps_limit: String) -> void :
    if fps_limit.is_valid_int():
        %fps_button.text = fps_limit
    else:
        %fps_button.text = "USETTINGS_UNLIMITED"

func connect_language_buttons() -> void :
    for button in %language_container.get_children():
        button.pressed.connect(change_language.bind(str(button.name)))

func change_language(locale: String) -> void :
    Settings.add_setting("locale", locale)
