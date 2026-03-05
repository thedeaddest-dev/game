extends PopupMain
class_name Tournament

@export var type: String

var rankings: Array[Dictionary]
var logs: Array
var end_time: int = 1771369200

func _ready() -> void :
    %rankings.visible = false
    %progress.visible = true

    for tab in %tabs.get_children():
        tab.pressed.connect(_on_tab_pressed.bind(tab.name))

    %tabs.get_child(0).toggle("leaderboard")

    super._ready()
    get_rankings()
    get_player()

func _on_tab_pressed(_type: String, player_id: Variant = null):
    %leaderboard.visible = false
    %rules.visible = false
    %recent.visible = false

    for i in range(3):
        %tabs.get_child(i).toggle(_type)

    match _type:
        "leaderboard":
            %leaderboard.visible = true
        "rules":
            %rules.visible = true
        "recent":
            %progress.visible = true
            %recent.visible = true
            %battles.visible = false
            for _log in %battles.get_children():
                _log.free()
            logs = []
            await get_logs(player_id)

func get_rankings():
    var res = await Server.rpc_call("get_leaderboard", {"type": "Tournament"})
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_FAILED_TO_LOAD_LB"))
    else:
        rankings.assign(res["data"])
        set_rankings()


func set_rankings():
    %rankings.visible = true
    %progress.visible = false
    for i in rankings.size():
        var ranking: TournamentCard = load("res://scenes/tournament/tournament_card.tscn").instantiate()
        ranking.setup(rankings[i])
        ranking.gui_input.connect(_on_show_player_log.bind(ranking.user_id))
        %rankings.add_child(ranking)
    %rankings_container.visible = true

func get_player():
    var res = await Server.rpc_call("get_leaderboard_player", {"type": "Tournament"}, true)
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_FAILED_TO_LOAD_PLAYER_RANKING_INFO"))
    else:
        if res["data"].is_empty():
            return
        %player.setup(res["data"])
        %player.gui_input.connect(_on_show_player_log.bind(Server.Player.user_id))
        %player.visible = true

func _on_show_player_log(event: InputEvent, player_id: String) -> void :
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_released():
        _on_tab_pressed("recent", player_id)

func get_logs(player_id: Variant):
    var body = {"full": true}
    if player_id:
        body = {"id": player_id, "full": true}
    var res = await Server.rpc_call("get_battle_log", body)
    if not res["success"]:
        Main.show_popup(tr("UBATTLE_LOG_FETCHING_ERROR"))
        super._on_exit_pressed()
    else:
        logs = res["data"]
        %battles.visible = true
        set_logs()

func set_logs():
    %battles.visible = true
    %progress.visible = false
    for i in logs.size():
        var _log: LogCard = load("res://scenes/arenas/log_card.tscn").instantiate()
        _log.setup(logs[i])
        %battles.add_child(_log)

func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_timer_timeout() -> void :
    var left = end_time - Time.get_unix_time_from_system()
    %end_time.text = Utils.format_time_left(left) if left > 0 else "Qualification Ended"
