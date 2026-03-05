extends Control
class_name Feats

@onready var feats_sort: HBoxContainer = %feats_sort
@onready var page_1: VBoxContainer = $page1
@onready var page_2: VBoxContainer = $page2
@onready var right: TextureButton = $"../right"
@onready var left: TextureButton = $"../left"

var current_sort = "in_progress"

var achievements = []
var page: int = 0


func _ready() -> void :
    for sort_node in feats_sort.get_children():
        sort_node.pressed.connect(sort_pressed.bind(str(sort_node.name)))


func sort_pressed(sort_name):
    for sort_node in feats_sort.get_children():
        sort_node.disabled = sort_name == str(sort_node.name)
    current_sort = sort_name
    page = 0
    setup()


func display():
    page = 0
    visible = true
    if achievements.size() == 0:
        %progress.visible = true
        await get_achievements()
    setup()


func get_completed():
    return achievements.filter( func(a: Achievement): return a.completed)


func get_achievements():
    var achievements_data = await DataService.request("achievements")
    if not achievements_data:
        await Main.show_popup("An Error occured while fetching Feats.")
        return

    var res = await Server.rpc_call("get_player_achievements")
    if not res["success"]:
        await Main.show_popup("An Error occured while fetching Feats.")
        return

    var player_achievements = res["data"]
    for achievement in achievements_data:
        var metadata = player_achievements["%d" % achievement.id]
        achievement["count"] = metadata.c
        achievement["completed"] = metadata.co
        achievement.progress = metadata.p
        achievements.append(Achievement.new(achievement))

    %progress.visible = false
    page_1.visible = true
    page_2.visible = true

    set_steam_achievements()


func set_steam_achievements():
    if SteamEngine.initialized and Server.Player.steam != null and int(Server.Player.steam) == SteamEngine.api.getSteamID():
        for a in achievements:
            if not a.completed:
                continue
            if not SteamEngine.api.setAchievement("%d" % a.id):
                printerr("Failed to set achievement: %d" % a.id)
                return

        if not SteamEngine.api.storeStats():
            printerr("Failed to store achievements")

func get_feats_to_display():
    if current_sort == "in_progress":
        return achievements.filter( func(a: Achievement): return !a.completed)
    return get_completed()


func change_page(direction: String):
    page += -1 if direction == "left" else 1
    page = clamp(page, 0, int(achievements.size() / 9))
    setup()


func setup():
    (page_1.get_children() + page_2.get_children()).map( func(node): node.visible = false)

    var feats_filtered = get_feats_to_display()
    var feats_to_display = feats_filtered.slice(page * 9, page * 9 + 9)

    left.visible = page != 0
    right.visible = feats_filtered.size() > page * 9 + 9

    for feat_index in feats_to_display.size():
        var feat = feats_to_display[feat_index]
        var parent = page_1 if feat_index < 4 else page_2
        var index_in_parent = feat_index - 4 if feat_index >= 4 else feat_index

        var feat_node = parent.get_child(index_in_parent)
        feat_node.setup(feat, "miscripedia")
        feat_node.visible = true


func _on_close_pressed() -> void :
    owner._on_exit_pressed()
