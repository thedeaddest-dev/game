extends PopupMain
class_name Leaderboard

@export var type: String

const header_text_map: Dictionary[String, String] = {"Battle": "ULEADERBOARD_BATTLE_ARENA_HEADER", "Platinum": "ULEADERBOARD_PLATINUM_ARENA_HEADER", "Daily": "ULEADERBOARD_DAILY_ARENA_HEADER"}

var rankings: Array[Dictionary]
var max_pages: int
var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()

func _ready() -> void :
    %rankings.visible = false
    %progress.visible = true
    %animation.play("RESET")
    %header_text.text = header_text_map[type]

    set_changer_opacity()

    %recent.visible = type == "Platinum"
    %prizes.visible = type == "Platinum"

    for node in [ %up, %down]:
        node.disable()
        node.pressed.connect(change_page.bind(node.name))

    super._ready()
    get_rankings()
    get_player()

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

func get_rankings():
    var res = await Server.rpc_call("get_leaderboard", {"type": type})
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_FAILED_TO_LOAD_LB"))
    else:
        rankings.assign(res["data"])
        max_pages = ceili(rankings.size() / 10.0)
        set_changer_opacity()
        set_rankings()
        %rankings.visible = true
        %progress.visible = false


func set_rankings():
    var curr = rankings.slice(page * 10, (page + 1) * 10)
    for i in range(10):
        if i > curr.size() - 1:
            %rankings.get_child(i).visible = false
        else:
            %rankings.get_child(i).visible = true
            %rankings.get_child(i).setup(curr[i], type == "Platinum")


func get_player():
    var res = await Server.rpc_call("get_leaderboard_player", {"type": type}, true)
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_FAILED_TO_LOAD_PLAYER_RANKING_INFO"))
    else:
        if res["data"].is_empty():
            return
        %player.setup(res["data"])
        %animation.play("show_player")


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_recent_pressed() -> void :
    var battle_log: BattleLog = load("res://scenes/arenas/battle_log.tscn").instantiate()
    UiManager.add_node_to_ui(battle_log)


func _on_prizes_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/arenas/weekly_prizes.tscn").instantiate())
