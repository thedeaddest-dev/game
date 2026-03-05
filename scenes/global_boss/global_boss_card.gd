extends Control
class_name GlobalBossCard

var pfp = preload("res://assets/scenes/main_ui/siloption_2.png")

func setup(ranking: Dictionary):
    %name.text = ranking.username
    %name.update()

    %avatar.texture = pfp
    HttpService.load_avatar( %avatar, ranking.user_id)
    %rankbg.visible = ranking.rank > 3
    %medal_container.visible = ranking.rank <= 3

    if ranking.rank <= 3:
        %medal.texture = load("res://assets/scenes/arenas/medal_%d.png" % ranking.rank)
    else:
        %rank.text = "%d" % ranking.rank
        %rank.update()

    %points.text = "%d" % ranking.points
    %points.update()


func _on_mouse_entered() -> void :
    modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    modulate = Color(1.0, 1.0, 1.0)
