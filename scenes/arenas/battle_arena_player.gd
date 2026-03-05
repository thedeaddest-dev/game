extends Control
class_name BattleArenaPlayer


func setup(ranking: Dictionary):
    %medal.visible = ranking.rank <= 3

    %avatar.texture = load("res://assets/scenes/main_ui/siloption_2.png")
    HttpService.load_avatar( %avatar, ranking.user_id)
    %name.text = ranking.username
    %name.max_width = 128 if %medal.visible else 170
    %name.update()

    if ranking.rank <= 3:
        %medal.texture = load("res://assets/scenes/arenas/medal_%d.png" % ranking.rank)

    %rank.text = "%d" % ranking.rank
    %record.text = "%d Win%s" % [ranking.points, "s" if ranking.points > 1 else ""]



func _on_mouse_entered() -> void :
    modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    modulate = Color(1.0, 1.0, 1.0)
