extends Control
class_name LeaderboardCard

var show_log: bool = false
var user_id: String
var pfp = preload("res://assets/scenes/main_ui/siloption_2.png")

func setup(ranking: Dictionary, _log: bool = false):
    show_log = _log
    %name.text = ranking.username
    %name.update()

    if _log:
        setup_log()

    HttpService.cancel_request_for_node( %avatar, "texture")
    %avatar.texture = pfp
    HttpService.load_avatar( %avatar, ranking.user_id)
    user_id = ranking.user_id
    %rankbg.visible = ranking.rank > 3
    %medal_container.visible = ranking.rank <= 3

    if ranking.rank <= 3:
        %medal.texture = load("res://assets/scenes/arenas/medal_%d.png" % ranking.rank)
    else:
        %rank.text = "%d" % ranking.rank
        %rank.update()

    %record.text = "%d-%d" % [ranking.metadata.wins, ranking.metadata.losses]
    %points.text = "%d" % ranking.points


func setup_log():
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    if !gui_input.is_connected(_on_gui_input):
        gui_input.connect(_on_gui_input)


func _on_mouse_entered() -> void :
    if show_log:
        UiManager.spawn_tooltip("Click to view recent games")
    modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    modulate = Color(1.0, 1.0, 1.0)


func _on_gui_input(event: InputEvent) -> void :
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        var battle_log: BattleLog = load("res://scenes/arenas/battle_log.tscn").instantiate()
        battle_log.player_id = user_id
        UiManager.add_node_to_ui(battle_log)
