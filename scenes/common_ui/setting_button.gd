extends TextureButton
class_name SettingsOption

var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)
var tooltip_map = {
    "exit": "Exit Game", 
    "fullscreen": "Toggle Fullscreen Mode", 
    "fx": "Toggle Battle FX", 
    "music": "Toggle Music", 
    "sfx": "Toggle SFX", 
    "ui": "Toggle User Interface", 
    "footstep": "Toggle Footsteps"
}


func _ready() -> void :
    mouse_entered.connect(_mouse_entered)
    mouse_exited.connect(_mouse_exited)


func _mouse_entered() -> void :
    modulate = hover_modulate
    UiManager.spawn_tooltip(tooltip_map[self.name])


func _mouse_exited() -> void :
    UiManager.delete_tooltip()
    modulate = normal_modulate
