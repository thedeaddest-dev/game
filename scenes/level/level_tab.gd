extends Button
class_name LevelTab

@export var selected: bool = false
@export var trait_icon: CompressedTexture2D
@export var tooltip: String

@onready var rank = %rank
@onready var child = $NinePatchRect


func _ready():
    child.pivot_offset = child.size / 2
    $icon.texture = trait_icon
    if trait_icon.load_path.contains("Rank"):
        rank.visible = true
        rank.text = str(Server.Player.level)
        rank.update()
    toggle()


func toggle():
    if selected:
        modulate = Color(1.2, 1.2, 1.2)
    else:
        modulate = Color(1, 1, 1)


func _on_button_down():
    SoundManager.play_once("ui/button_click")
    child.scale.y *= -1
    %icon.position.y += 1


func _on_button_up():
    child.scale.y *= -1
    %icon.position.y -= 1


func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip(tooltip)
    SoundManager.play_once("ui/button_roll")
    if !selected:
        modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    if !selected:
        modulate = Color(1, 1, 1)
