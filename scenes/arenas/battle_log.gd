extends PopupMain
class_name BattleLog

@export var player_id: String

var logs: Array
var max_pages: int
var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()

@onready var cards: VBoxContainer = %battles

func _ready():
    super._ready()
    set_changer_opacity()
    for node in [ %up, %down]:
        node.pressed.connect(change_page.bind(node.name))

    await get_logs()
    %progress.visible = false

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
        set_logs()
    elif direction == "up" and page != 0:
        page -= 1
        set_logs()

func get_logs():
    var body = {}
    if player_id:
        body = {"id": player_id}
    var res = await Server.rpc_call("get_battle_log", body)
    if not res["success"]:
        Main.show_popup(tr("UBATTLE_LOG_FETCHING_ERROR"))
        super._on_exit_pressed()
    else:
        logs = res["data"]
        %battles.visible = true
        max_pages = ceili(logs.size() / 4.0)
        page = 0
        set_logs()

func set_logs():
    var curr = logs.slice(page * 4, (page + 1) * 4)
    for i in range(4):
        if i > curr.size() - 1:
            cards.get_child(i).visible = false
        else:
            cards.get_child(i).visible = true
            cards.get_child(i).setup(curr[i])


func _on_close_pressed() -> void :
    super._on_exit_pressed()
