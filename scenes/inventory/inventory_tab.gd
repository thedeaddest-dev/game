@tool
extends Button
class_name InventoryTab

@export var selected: bool = false


func _ready():
    setup()


func setup():
    disabled = selected
    %unselected.visible = !selected
    %selected.visible = selected
    add_theme_color_override("font_color", Color("#263A4E") if selected else Color("#DCE9F4"))
    add_theme_color_override(
        "font_disabled_color", Color("#263A4E") if selected else Color("#DCE9F4")
    )


func _on_mouse_entered() -> void :
    if !selected:
        modulate = Color(1.5, 1.5, 1.5)


func _on_mouse_exited() -> void :
    modulate = Color(1, 1, 1)
