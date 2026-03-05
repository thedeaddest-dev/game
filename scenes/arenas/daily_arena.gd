extends PopupMain
class_name DailyArena

@onready var sprites: Array = %arena_bg.get_children()

var ticket
var searching: ArenaSearching
var time_left: int


func _ready():
    %progress.setup()
    super._ready()
    load_arena_info()
    Server.Player.finished_battle.connect(load_arena_info)
    Server.socket.received_matchmaker_matched.connect(_on_matched)
    Server.socket.closed.connect(_on_close_pressed)
    Notifications.on_bot_match.connect(_on_bot_match)

    for i in [2, 3, 4, 1]:
        var miscrit: PlayerMiscrit = Server.Player.miscrits[Server.Player.team[i - 1]]
        get_node("%%miscrit%d" % i).setup(miscrit)
        await Utils.sleep(randf_range(0, 0.5))


func load_arena_info():
    %join.disable()
    %instant_heal.disable()
    var success = await Server.Player.get_arena("daily")
    if not success:
        await Main.show_popup(
            tr("GERRORS_DAILY_ARENA_INFROMATION_RETRIEVE_FAILED")
        )
    else:
        var info = Server.Player.daily_arena
        %join.enable()
        %instant_heal.enable()
        if Server.Player.is_team_injured():
            await Utils.sleep(0.5)
            %animation.play("heal_needed")
        time_left = info["time_left"]
        %timer.start()
        %progress.value = min(5, info.stats["da_daily_wins"])
        %progress.setup()
        set_rewards(info.rewards)


func set_rewards(rewards: Dictionary):
    %reward1.setup(rewards["1"])
    %reward3.setup(rewards["3"])
    var miscrit = Server.MiscritDict[int(rewards["yesterday"])]
    HttpService.load_miscrit( %rewardimg, "texture", miscrit, 0, "avatars")
    miscrit = Server.MiscritDict[int(rewards["5"].data.id)]
    HttpService.load_miscrit( %avatar, "texture", miscrit, 0, "avatars")


func _on_join_pressed():
    if Server.Player.all_miscrits_dead():
        return await Main.show_popup(tr("GERRORS_ARENA_ALL_MISCRITS_FALLEN_HEAL_THEM"))
    elif !Server.Player.all_miscrits_unique():
        return await Main.show_popup(tr("GERRORS_DAILY_ARENA_ALL_MISCRITS_MUST_BE_UNIQUE"))
    elif Server.Player.team.size() != 4:
        return await Main.show_popup(tr("GERRORS_DAILY_ARENA_MUST_HAVE_FULL_TEAM"))
    elif !Server.Player.all_miscrits_maxed():
        return await Main.show_popup(tr("GERRORS_DAILY_ARENA_TEAM_MUST_BE_MAX_LVL"))

    %join.disable()
    %instant_heal.disable()

    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    searching.disconnect_fail = true
    UiManager.add_node_to_ui(searching)
    searching.cancelled.connect(_on_cancel)

    ticket = await Server.socket.add_matchmaker_async("*", 2, 2, {"type": "Daily"})
    if ticket.is_exception():
        %join.enable()
        %instant_heal.enable()
        await searching._on_exit_pressed()
        if ticket.get_exception().message.contains("Matchmaker is disabled"):
            await Main.show_popup(tr("GERRORS_ARENAS_DISABLED"))
        else:
            await Main.show_popup(tr("GERRORS_FAILED_TO_JOIN_QUEUE"))
        return

    %mtimer.start(Constants.BOT_TIMEOUT)


func _on_matched(p_matched: NakamaRTAPI.MatchmakerMatched):
    if Server.current_battle_id:
        return
    %mtimer.stop()
    await searching._on_exit_pressed()
    UiManager.spawn_battle(p_matched.match_id)
    ticket = null
    %join.enable()
    %instant_heal.enable()

func _on_bot_match(match_id: String):
    %mtimer.stop()
    if searching:
        await searching._on_exit_pressed()
    UiManager.spawn_battle(match_id)


func _on_mtimer_timeout() -> void :
    %mtimer.stop()
    var removed = await Server.socket.remove_matchmaker_async(ticket.ticket)
    if removed.is_exception():
        await Main.show_popup(tr("GERRORS_AN_ERROR_OCCURED"))


func _on_close_pressed() -> void :
    if searching:
        await searching._on_exit_pressed()
    Server.socket.received_matchmaker_matched.disconnect(_on_matched)
    super._on_exit_pressed()


func _on_cancel(timed_out: bool):
    var removed = null
    if !timed_out and ticket:
        removed = await Server.socket.remove_matchmaker_async(ticket.ticket)
    %mtimer.stop()
    %join.enable()
    %instant_heal.enable()
    if removed and removed.is_exception():
        await Main.show_popup(tr("GERRORS_AN_ERROR_OCCURED"))


func _on_leaderboard_pressed() -> void :
    var leaderboard: Leaderboard = load("res://scenes/arenas/leaderboard.tscn").instantiate()
    leaderboard.type = "Daily"
    UiManager.add_node_to_ui(leaderboard)


func _on_instant_heal_pressed() -> void :
    Main.show_popup(
        tr("UARENA_HEAL_MISCRITS_FOR_5_PLAT"), 
        tr("GCONFIRMATION"), 
        tr("GYES"), 
        true, 
        null, 
        instant_heal
    )

func instant_heal():
    %join.disable()
    %instant_heal.disable()
    if await Server.instant_heal():
        %animation.play("heal_needed_hide")
    %join.enable()
    %instant_heal.enable()


func _on_timer_timeout() -> void :
    if time_left <= 0:
        await load_arena_info()
        return
    %timerbg.visible = true
    time_left -= 1
    %time_left.text = tr("GRESETS_IN") + Utils.format_time_left_small(time_left)
