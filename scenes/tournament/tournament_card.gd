extends NinePatchRect
class_name TournamentCard

@export var player: bool = false

var user_id: String
var pfp = preload("res://assets/scenes/main_ui/siloption_2.png")

func setup(ranking: Dictionary):
    if player:
        texture = load("res://assets/scenes/tournament/InnerButtonHighlight.png")

    %name.text = ranking.username

    HttpService.cancel_request_for_node( %avatar, "texture")
    %avatar.texture = pfp

    HttpService.load_avatar( %avatar, Server.Player.user_id if player else ranking.user_id)
    user_id = Server.Player.user_id if player else ranking.user_id

    if player:
        %name.add_theme_color_override("font_color", Color("#401302"))
        %record.add_theme_color_override("font_color", Color("#401302"))
        %points.add_theme_color_override("font_color", Color("#401302"))

    %rankbg.visible = ranking.rank > 3
    %medal.visible = ranking.rank <= 3

    if ranking.rank <= 3:
        %medal.texture = load("res://assets/scenes/arenas/medal_%d.png" % ranking.rank)
    else:
        %rank.text = "%d" % ranking.rank
        %rank.update()

    %record.text = "%d-%d" % [ranking.metadata.t_wins, ranking.metadata.t_losses]
    %points.text = "%d" % ranking.points


func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip("Click to view recent games")
    modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    modulate = Color(1.0, 1.0, 1.0)
