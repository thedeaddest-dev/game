extends Control
class_name ArenaBonus

@export var count: int
var completed: bool


func _ready():
    %bonus.texture = load("res://assets/scenes/arenas/PlatinumArenaBonusBox%d.png" % count)


func setup(_completed: bool):
    completed = _completed
    %checkmark.visible = completed
    if completed:
        %bg.modulate = Color(1, 1, 1, 0.6)
    else:
        %bg.modulate = Color(1, 1.2, 1.1, 1)


func _on_mouse_entered() -> void :
    var message = ""
    if completed:
        message = tr("UARENA_BONUS_ALREADY_RECEIVED")
    else:
        message = tr("UARENA_BONUS_WIN_FOR_BONUS") % count
    UiManager.spawn_tooltip(message)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
