extends PopupMain
class_name RandomArena

var ticket
var searching: ArenaSearching
var time_left

func _ready():
    super._ready()
    %name.text = Server.Player.display_name
    %name.update()
    HttpService.load_avatar( %avatar, Server.Player.user_id)
    load_arena_info()
    Server.socket.received_matchmaker_matched.connect(_on_matched)
    Server.socket.closed.connect(_on_close_pressed)

    if Server.Player.location.name == "vi_town":
        %title_text.text = "Volcano Island Random Arena"

func load_arena_info():
    %join.disable()
    %time_left.visible = false
    %wins.visible = false
    %record.visible = false
    %timer.stop()

    var success = await Server.Player.get_arena("random")
    if not success:
        await Main.show_popup(
            tr("GERRORS_RANDOM_ARENA_INFROMATION_RETRIEVE_FAILED")
        )
        return

    var info = Server.Player.random_arena
    %join.enable()

    %loading.visible = false
    %rewards.visible = true
    for reward in %rewards.get_children():
        reward.setup(info.rewards[str(reward.wins)], info.stats["ra_monthly_wins"])

    %record.visible = true
    %wins.visible = true
    %banned.visible = info["banned"]
    if info["banned"]:
        %join.disable()

    %record.text = tr("UARENA_LIFETIME") % [info.stats["ra_wins"], info.stats["ra_losses"]]
    %wins.text = tr("UARENA_WEEKLY_WINS") % info.stats["ra_monthly_wins"]

    time_left = info.time_left
    %timer.start()

func _on_join_pressed():
    %join.disable()
    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    await UiManager.add_node_to_ui(searching)
    searching.cancelled.connect(_on_cancel)

    ticket = await Server.socket.add_matchmaker_async("*", 2, 2, {"type": "Random"})
    if ticket.is_exception():
        %join.enable()
        await searching._on_exit_pressed()
        await Main.show_popup(tr("GERRORS_FAILED_TO_JOIN_QUEUE"))
        return


func _on_matched(p_matched: NakamaRTAPI.MatchmakerMatched):
    if Server.current_battle_id:
        return
    %join.enable()
    _on_close_pressed()
    Server.current_battle_id = p_matched.match_id
    var stage: RandomArenaStage = load("res://scenes/arenas/random_arena_stage.tscn").instantiate()
    await UiManager.add_node_to_ui(stage)
    ticket = null

func _on_cancel(_timed_out: bool):
    %join.enable()
    if ticket:
        var removed = await Server.socket.remove_matchmaker_async(ticket.ticket)
        if removed.is_exception():
            await Main.show_popup(tr("GERRORS_AN_ERROR_OCCURED"))

func _on_close_pressed() -> void :
    if searching:
        await searching._on_exit_pressed()
    Server.socket.received_matchmaker_matched.disconnect(_on_matched)
    super._on_exit_pressed()


func _on_timer_timeout() -> void :
    if time_left <= 0:
        await load_arena_info()
        return
    time_left -= 1
    %time_left.text = tr("GTIME_LEFT") % Utils.format_time_left(time_left)
    %time_left.visible = true
