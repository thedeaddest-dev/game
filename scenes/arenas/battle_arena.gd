extends PopupMain
class_name BattleArena

var ticket
var time_left: int
var searching: ArenaSearching
var rankings: Array[Dictionary]
var max_pages: int
var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()

func _ready():
    super._ready()
    load_arena_info()
    load_leaderboard()
    Server.Player.finished_battle.connect(load_arena_info)
    Server.socket.received_matchmaker_matched.connect(_on_matched)
    Server.socket.closed.connect(_on_close_pressed)
    Notifications.on_bot_match.connect(_on_bot_match)

    for node in [ %up, %down]:
        node.pressed.connect(change_page.bind(node.name))

    if Server.Player.location.name == "vi_town":
        %title_text.text = "Volcano Island Battle Arena"

    for i in [4, 3, 2, 1]:
        var miscrit: PlayerMiscrit = Server.Player.miscrits[Server.Player.team[i - 1]]
        get_node("%%miscrit%d" % i).setup(miscrit)
        await Utils.sleep(randf_range(0, 0.5))


func set_changer_opacity():
    if page == 0:
        %up.disable()
    else:
        %up.enable()
    if page == max_pages - 1:
        %down.disable()
    else:
        %down.enable()

func change_page(direction: String):
    if direction == "down" and page < max_pages - 1:
        page += 1
        set_rankings()
    elif direction == "up" and page != 0:
        page -= 1
        set_rankings()


func load_arena_info():
    %name.text = Server.Player.display_name
    HttpService.load_avatar( %avatar, Server.Player.user_id)

    %join.disable()
    %instant_heal.disable()
    %reward.visible = false
    %time_left.visible = false
    %weekly_wins.visible = false
    %record.visible = false
    %timer.stop()

    var success = await Server.Player.get_arena("battle")
    if not success:
        await Main.show_popup(tr("GERRORS_BATTLE_ARENA_INFROMATION_RETRIEVE_FAILED"))
        return

    var info = Server.Player.battle_arena
    %join.enable()
    %instant_heal.enable()
    for reward in %rewards.get_children():
        reward.setup(info.stats["ba_weekly_wins"] >= reward.count, info.rewards["%d" % reward.count])

    %reward.visible = true
    %record.visible = true
    %weekly_wins.visible = true

    %record.text = tr("UARENA_LIFETIME") % [info.stats["ba_wins"], info.stats["ba_losses"]]
    %progress.setup(info.stats["ba_weekly_wins"])
    %weekly_wins.text = tr("UARENA_WEEKLY_WINS") % info.stats["ba_weekly_wins"]
    var reward_id = int(info.rewards["35"].data.id)
    var miscrit = Server.MiscritDict[reward_id]
    %reward.text = tr("UBATTLE_ARENA_WIN_35_BATTLES_TO_WIN") % miscrit.get_display_name(0)
    HttpService.load_miscrit( %rewardimg, "texture", miscrit, 0, "avatars")

    time_left = info.time_left
    %timer.start()

    if Server.Player.is_team_injured():
        await Utils.sleep(0.5)
        %animation.play("heal_needed")


func _on_join_pressed():
    if Server.Player.all_miscrits_dead():
        return Main.show_popup(tr("GERRORS_ARENA_ALL_MISCRITS_FALLEN_HEAL_THEM"))
    elif !Server.Player.all_miscrits_unique():
        return Main.show_popup(tr("GERRORS_BATTLE_ARENA_ALL_MISCRITS_MUST_BE_UNIQUE"))
    elif Server.Player.team.size() != 4:
        return Main.show_popup(tr("GERRORS_BATTLE_ARENA_MUST_HAVE_FULL_TEAM"))

    %join.disable()
    %instant_heal.disable()

    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    searching.disconnect_fail = true
    UiManager.add_node_to_ui(searching)
    searching.cancelled.connect(_on_cancel)

    ticket = await Server.socket.add_matchmaker_async("*", 2, 2, {"type": "Default"})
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


func _on_timer_timeout() -> void :
    if time_left <= 0:
        await load_arena_info()
        return
    time_left -= 1
    %time_left.text = tr("GTIME_LEFT") % Utils.format_time_left(time_left)
    %time_left.visible = true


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


func load_leaderboard():
    var res = await Server.rpc_call("get_leaderboard", {"type": "Weekly Battle"})
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_FAILED_TO_LOAD_LB"))
    else:
        rankings.assign(res["data"])
        max_pages = ceili(rankings.size() / 7.0)
        max_pages = max(max_pages, 1)
        set_changer_opacity()
        set_rankings()
        %rankings.visible = true
        %loading.visible = false


func set_rankings():
    var curr = rankings.slice(page * 7, (page + 1) * 7)
    for i in range(7):
        var rank = %rankings.get_child(i)
        if i > curr.size() - 1:
            rank.visible = false
        else:
            rank.visible = true
            rank.setup(curr[i])


func _on_leaderboard_button_pressed() -> void :
    var leaderboard: Leaderboard = load("res://scenes/arenas/leaderboard.tscn").instantiate()
    leaderboard.type = "Battle"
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
