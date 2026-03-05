extends PopupMain
class_name AnonDuel

var username: String
var searching: ArenaSearching
var no_relic: Variant
var ticket

func setup(_notif: NakamaAPI.ApiNotification, data: Dictionary):
    %duel_header.text = tr("UANON_DUEL_CHALLENGED_MESSAGE") % data.display_name
    HttpService.load_avatar( %avatar, data.user_id)
    Server.socket.received_matchmaker_matched.connect(_on_matched)
    username = data.username
    no_relic = data.noRelic


func _on_accept_pressed() -> void :
    %accept.disable()
    %reject.disable()

    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    UiManager.add_node_to_ui(searching)
    searching.cancelled.connect(_on_cancel)
    searching.setup(true, true)

    %timer.start(60)
    var props = {"opponent": username, "type": "Duel", "accept": "true"}
    props["noRelic"] = no_relic

    ticket = await Server.socket.add_matchmaker_async("*", 2, 2, props)
    if ticket.is_exception():
        %timer.stop()
        await searching._on_exit_pressed()
        if ticket.get_exception().message.contains("Matchmaker is disabled"):
            await Main.show_popup(tr("GERRORS_ARENAS_DISABLED"))
        else:
            await Main.show_popup(tr("GERRORS_FAIILED_TO_ACCEPT_DUEL"))
        _on_reject_pressed()
        return


func _on_matched(p_matched: NakamaRTAPI.MatchmakerMatched):
    %timer.stop()
    await searching._on_exit_pressed()
    UiManager.spawn_battle(p_matched.match_id)
    super._on_exit_pressed()


func _on_cancel(_timed_out: bool):
    %timer.stop()
    if ticket:
        await Server.socket.remove_matchmaker_async(ticket.ticket)
    _on_reject_pressed()


func _on_timer_timeout() -> void :
    %timer.stop()
    Server.socket.received_matchmaker_matched.disconnect(_on_matched)
    searching.show_x(true)


func _on_reject_pressed() -> void :
    super._on_exit_pressed()
