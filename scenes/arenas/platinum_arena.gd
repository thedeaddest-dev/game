extends PopupMain
class_name PlatinumArena

@onready var sprites: Array = %arena_bg.get_children()

var ticket
var searching: ArenaSearching


func _ready():
    %progress.setup()
    super._ready()
    load_arena_info()
    Server.Player.finished_battle.connect(load_arena_info)
    Server.socket.received_matchmaker_matched.connect(_on_matched)
    Server.socket.closed.connect(_on_close_pressed)
    Notifications.on_bot_match.connect(_on_bot_match)
    %tournament.visible = Server.tournament

    if Server.Player.location.name == "vi_town":
        %arena_bg.texture = load("res://assets/scenes/arenas/vi.jpg")
        %title_text.text = "Volcano Island Platinum Arena"

    for i in [2, 3, 4, 1]:
        var miscrit: PlayerMiscrit = Server.Player.miscrits[Server.Player.team[i - 1]]
        get_node("%%miscrit%d" % i).setup(miscrit)
        await Utils.sleep(randf_range(0, 0.5))


func load_arena_info():
    %join.disable()
    %instant_heal.disable()
    var success = await Server.Player.get_arena("platinum")
    if not success:
        await Main.show_popup(
            tr("GERRORS_PLAT_ARENA_INFROMATION_RETRIEVE_FAILED")
        )
    else:
        var info = Server.Player.platinum_arena
        %join.enable()
        %instant_heal.enable()
        if Server.Player.is_team_injured():
            await Utils.sleep(0.5)
            %animation.play("heal_needed")
        %streak.text = "%d" % info["pa_streak"]
        for bonus in %bonuses.get_children():
            bonus.setup(info["pa_max_streak"] >= bonus.count)
        %progress.value = info["pa_cap"]
        %progress.setup()


func _on_join_pressed():
    if Server.Player.all_miscrits_dead():
        return Main.show_popup(tr("GERRORS_ARENA_ALL_MISCRITS_FALLEN_HEAL_THEM"))
    elif !Server.Player.all_miscrits_unique():
        return Main.show_popup(tr("GERRORS_PLAT_ARENA_ALL_MISCRITS_MUST_BE_UNIQUE"))
    elif Server.Player.team.size() != 4:
        return Main.show_popup(tr("GERRORS_PLAT_ARENA_MUST_HAVE_FULL_TEAM"))
    elif !Server.Player.all_miscrits_maxed():
        return Main.show_popup(tr("GERRORS_PLAT_ARENA_TEAM_MUST_BE_MAX_LVL"))
    elif Server.Player.get_team_rating() > 12:
        UiManager.add_node_to_ui(load("res://scenes/popup/rating_system.tscn"))
        return

    if !Server.Player.is_team_injured():
        _on_join_continue()
    else:
        Main.show_popup(
            tr("GERRORS_MISCRITS_NOT_FULL_HP"), tr("GCONFIRM"), tr("GYES"), 
            true, tr("GNO"), _on_join_continue, func(): return
        )


func _on_join_continue():
    %join.disable()
    %instant_heal.disable()

    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    searching.disconnect_fail = true
    UiManager.add_node_to_ui(searching)
    searching.cancelled.connect(_on_cancel)

    ticket = await Server.socket.add_matchmaker_async("*", 2, 2, {"type": "Platinum"})
    if ticket.is_exception():
        %join.enable()
        %instant_heal.enable()
        await searching._on_exit_pressed()
        if ticket.get_exception().message.contains("Matchmaker is disabled"):
            await Main.show_popup(tr("GERRORS_ARENAS_DISABLED"))
        else:
            await Main.show_popup(tr("GERRORS_FAILED_TO_JOIN_QUEUE"))
        return

    %timer.start(Constants.BOT_TIMEOUT)


func _on_matched(p_matched: NakamaRTAPI.MatchmakerMatched):
    print("Battle found ", Server.current_battle_id)
    if Server.current_battle_id:
        return
    %timer.stop()
    await searching._on_exit_pressed()
    UiManager.spawn_battle(p_matched.match_id)
    ticket = null
    %join.enable()
    %instant_heal.enable()


func _on_close_pressed() -> void :
    if searching:
        await searching._on_exit_pressed()
    Server.socket.received_matchmaker_matched.disconnect(_on_matched)
    super._on_exit_pressed()


func _on_cancel(timed_out: bool):
    var removed = null
    if !timed_out and ticket:
        removed = await Server.socket.remove_matchmaker_async(ticket.ticket)
    %timer.stop()
    %join.enable()
    %instant_heal.enable()
    if removed and removed.is_exception():
        await Main.show_popup(tr("GERRORS_AN_ERROR_OCCURED"))


func _on_leaderboard_pressed() -> void :
    var leaderboard: Leaderboard = load("res://scenes/arenas/leaderboard.tscn").instantiate()
    leaderboard.type = "Platinum"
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


func _on_bot_match(match_id: String):
    %timer.stop()
    if searching:
        await searching._on_exit_pressed()
    UiManager.spawn_battle(match_id)


func _on_timer_timeout() -> void :
    %timer.stop()
    var removed = await Server.socket.remove_matchmaker_async(ticket.ticket)
    if removed.is_exception():
        await Main.show_popup(tr("GERRORS_AN_ERROR_OCCURED"))


func _on_tournament_pressed() -> void :
    var tournament: Tournament = load("res://scenes/tournament/tournament.tscn").instantiate()
    UiManager.add_node_to_ui(tournament)
