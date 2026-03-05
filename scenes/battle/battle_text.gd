extends Control
class_name BattleText


func setup(_text: String, type: String = "Neutral"):
    var color = Color.WHITE

    match type:
        "red":
            color = Color("#FF0000")
        "green":
            color = Color("#00FF00")
        "yellow":
            color = Color("#FFFF00")
        _:
            pass

    $text.text = _text
    $text.add_theme_color_override("font_color", color)
    $text.update()


func _on_animation_player_animation_finished(_name: StringName) -> void :
    self.queue_free()
