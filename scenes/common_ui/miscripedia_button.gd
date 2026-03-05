extends DefaultTextureButton

@export var override: bool = false


func _ready():
    no_flip = true
    super._ready()


func _on_pressed() -> void :
    if override:
        return
    Notifications.show_blocking_popup(load("res://scenes/miscripedia/miscripedia.tscn").instantiate())
