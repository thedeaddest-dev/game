extends PopupMain
class_name CreateDuel

var regex = RegEx.new()

var searching: ArenaSearching
var ticket

func _ready() -> void :
    regex.compile("^[a-zA-Z0-9_]*$")
    %normal.disable()
    %norelic.disable()
    _on_username_input_text_changed("")
    Server.socket.received_matchmaker_matched.connect(_on_matched)
    Server.socket.closed.connect(_on_close_pressed)
    super._ready()


func _on_username_input_text_changed(text: String) -> void :
    if %username_input.text.length() == 0:
        %normal.disable()
        %norelic.disable()
    else:
        %normal.enable()
        %norelic.enable()

    var cursor_pos = %username_input.caret_column
    var valid = ""
    var offset = 0

    for i in text.length():
        if regex.search(text[i]):
            valid += text[i]
        elif i < cursor_pos:
            offset += 1

    %username_input.text = valid.to_lower()
    %username_input.caret_column = cursor_pos - offset


func _on_norelic_pressed() -> void :
    _on_create_pressed(true)

func _on_create_pressed(no_relic: bool = false) -> void :
    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    await UiManager.add_node_to_ui(searching)
    searching.setup(true)
    searching.cancelled.connect(_on_cancel)

    %timer.start(60)
    var props = {"opponent": %username_input.text.rstrip(" "), "type": "Duel"}
    props["noRelic"] = "true" if no_relic else "false"

    ticket = await Server.socket.add_matchmaker_async("*", 2, 2, props)
    if ticket.is_exception():
        %timer.stop()
        %normal.enable()
        %norelic.enable()
        await searching._on_exit_pressed()
        if ticket.get_exception().message.contains("Matchmaker is disabled"):
            await Main.show_popup(tr("GERRORS_ARENAS_DISABLED"))
        elif ticket.get_exception().message.contains("Invalid Username"):
            await Main.show_popup(tr("UCREATE_DUEL_INVALID_USERNAME"))
        else:
            await Main.show_popup(tr("UCREATE_DUEL_FAILED"))
        return


func _on_matched(p_matched: NakamaRTAPI.MatchmakerMatched):
    %normal.enable()
    %norelic.enable()
    %timer.stop()
    await searching._on_exit_pressed()
    UiManager.spawn_battle(p_matched.match_id)


func _on_cancel(_timed_out: bool):
    %timer.stop()
    %normal.enable()
    %norelic.enable()
    if ticket:
        var removed = await Server.socket.remove_matchmaker_async(ticket.ticket)
        if removed.is_exception():
            await Main.show_popup(tr("GERRORS_AN_ERROR_OCCURED"))


func _on_timer_timeout() -> void :
    %timer.stop()
    %normal.enable()
    %norelic.enable()
    Server.socket.received_matchmaker_matched.disconnect(_on_matched)
    searching.show_x(true)

func _on_close_pressed() -> void :
    if searching:
        await searching._on_exit_pressed()
    Server.socket.received_matchmaker_matched.disconnect(_on_matched)
    super._on_exit_pressed()
