extends PopupMain
class_name RandomArenaStage

var OpCode = BattleEnum.RandomOpcode
var stage = "ban"
var time: int

var bans: Array[int] = []
var picks: Array[int]


func _enter_tree() -> void :
    UiManager.release_all_inputs_block()
    Notifications.enter_battle()
    %ban.disable()
    %pick.disable()

func _ready():
    super._ready()

    UiManager.block_all_inputs("start_battle")
    for node in %miscrits.get_children():
        node.pressed.connect(_on_pressed.bind(node.get_index()))

    Server.reconnected.connect(_on_connect)
    _on_connect()
    await Server.send_battle_state(OpCode.READY, {})


func _on_connect():
    Server.socket.closed.connect(_on_socket_close)
    Server.socket.received_match_state.connect(_on_match_state)
    if Server.socket.closed.is_connected(Server._on_socket_close):
        Server.socket.closed.disconnect(Server._on_socket_close)

    var battle = await Server.socket.join_match_async(Server.current_battle_id)
    if battle.is_exception():
        push_error("Failed to join battle")
        Main.fatal_error("battle_socket", 0, "Failed to join battle")
        return

func _on_pressed(idx: int):
    var node: RandomArenaMiscrit = %miscrits.get_child(idx)
    var curr = bans if stage == "ban" else picks
    var max_count = 6 if stage == "ban" else 4
    if curr.size() < max_count:
        node.select()
        if !curr.has(node.miscrit.id):
            curr.append(node.miscrit.id)
        else:
            curr.erase(node.miscrit.id)
    elif curr.size() == max_count:
        if curr.has(node.miscrit.id):
            node.select()
            curr.erase(node.miscrit.id)

    if stage == "ban":
        update_bans()
    else:
        update_picks()

func update_bans():
    %footer.text = tr("URAS_SELECTED_D_D") % [bans.size(), 6]
    if bans.size() == 6:
        %ban.enable()
    else:
        %ban.disable()

func update_picks():
    %footer.text = tr("URAS_SELECTED_D_D") % [picks.size(), 4]
    if picks.size() == 4:
        %pick.enable()
    else:
        %pick.disable()

    for i in range(4):
        if i > picks.size() - 1:
            %player_crits.get_child(i).empty()
        else:
            var miscrit = Server.MiscritDict[picks[i]]
            %player_crits.get_child(i).setup(miscrit, 3)

func ban_selected(data: Array):
    var all_bans: Array[int]
    for id in data:
        all_bans.append(int(id))
    for node in %miscrits.get_children():
        var id = int(node.miscrit.id)
        if all_bans.has(id):
            node.ban()

func setup_grid(data: Array):
    for node in %miscrits.get_children():
        node.setup(int(data[node.get_index()]))
    %timerbg.visible = true
    time = 40
    %timer.start(1)
    UiManager.release_all_inputs_block()

func update_stage(data: Array):
    stage = "pick"
    %header.text = tr("URAS_SELECT_FOUR_MISCRITS_TO_PICK")
    %footer.text = tr("URAS_SELECTED_D_D") % [0, 4]
    ban_selected(data)
    for node in %miscrits.get_children():
        node.stage = "pick"
    %ban.visible = false
    %pick.visible = true

func set_final_teams(data: Dictionary):
    for i in range(4):
        var id = int(data.player1[i])
        %player1_crits.get_child(i).setup(Server.MiscritDict[id], 3)
    for i in range(4):
        var id = int(data.player2[i])
        %player2_crits.get_child(i).setup(Server.MiscritDict[id], 3)

func _on_match_state(state: NakamaRTAPI.MatchData):
    var data = JSON.parse_string(state.data)
    var opcode = int(state.op_code)

    match opcode:
        OpCode.START:
            %blocker.visible = false
            setup_grid(data)
        OpCode.UPDATE:
            time = 40
            %timer.start(1)
            update_stage(data)
            %blocker.visible = false
        OpCode.TERMINATE:
            Main.show_popup(tr("URAS_TIME_LIMIT_REACHED"), tr("URAS_TIMEOUT"), tr("GEXIT"), false, null, on_exit)
        OpCode.PREPARE:
            %ui.visible = false
            set_final_teams(data)
            %preparing.visible = true
        OpCode.MATCH:
            Server.socket.closed.disconnect(_on_socket_close)
            Server.socket.received_match_state.disconnect(_on_match_state)
            UiManager.release_all_inputs_block()
            Server.current_battle_id = data.matchId
            Loader.add_scene_to_load("res://scenes/battle/battle.tscn")
            _on_exit_pressed()
        _:
            pass

func _on_socket_close():
    Server.socket.received_match_state.disconnect(_on_match_state)
    Server.socket.closed.disconnect(_on_socket_close)
    UiManager.add_node_to_ui(load("res://scenes/popup/retry_battle_socket.tscn").instantiate())


func _on_ban_pressed() -> void :
    %ban.disable()
    %blocker.visible = true
    %header.text = tr("URAS_WAITING_FOR_OPPONENT")
    %footer.text = ""
    await Server.send_battle_state(OpCode.BAN, {"bans": bans})


func _on_pick_pressed() -> void :
    %pick.disable()
    %blocker.visible = true
    %header.text = tr("URAS_WAITING_FOR_OPPONENT")
    %footer.text = ""
    await Server.send_battle_state(OpCode.PICK, {"picks": picks})


func _on_timer_timeout() -> void :
    if time == 0:
        %timer.stop()
        return
    time -= 1
    %time_left.text = "%ds" % time
    if time <= 5:
        SoundManager.play_once("ui/tick_02")


func on_exit() -> void :
    Server.current_battle_id = ""
    Server.spectator = false
    Server.socket.closed.connect(Server._on_socket_close)
    Main.exit_battle.emit("none", "none")

    UiManager.release_all_inputs_block()
    UiManager.battle_scene = null
    BattleAnimator.battle = null
    Notifications.exit_battle()
    _on_exit_pressed()
