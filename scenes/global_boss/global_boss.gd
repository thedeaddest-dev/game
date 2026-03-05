extends PopupMain
class_name GlobalBoss

var rankings: Array[Dictionary]
var max_pages: int
var time_left: int
var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()

func _ready() -> void :
    %rankings.visible = false
    %progress.visible = true
    %animation.play("RESET")
    set_changer_opacity()
    Main.fade_exit_from_batle.connect(load_info)

    for node in [ %up, %down]:
        node.disable()
        node.pressed.connect(change_page.bind(node.name))

    super._ready()
    load_info()

func load_info():
    get_rankings()
    get_player()
    get_global_boss()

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
    var res = await Server.rpc_call("get_leaderboard", {"type": "GlobalBoss"})
    if not res["success"]:
        await Main.show_popup(tr("UGLOBAL_BOSS_FAILED_TO_LOAD_LEADERBOARD_RANKING"))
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
            %rankings.get_child(i).setup(curr[i])


func get_player():
    var res = await Server.rpc_call("get_leaderboard_player", {"type": "GlobalBoss"}, true)
    if not res["success"]:
        await Main.show_popup(tr("UGLOBAL_BOSS_FAILED_TO_LOAD_PLAYER_RANKING"))
    else:
        if res["data"].is_empty():
            return
        %player.setup(res["data"])
        %animation.play("show_player")

func get_global_boss():
    %join.disable()
    var res = await Server.rpc_call("get_global_boss", {}, true)
    if not res["success"]:
        await Main.show_popup(tr("UGLOBAL_BOSS_FAILED_TO_LOAD_BOSS"))
    else:
        var data = res["data"]
        %hp_label.visible = !data.ended
        %chp.visible = !data.ended
        %join.visible = !data.ended
        if !data.ended:
            %chp.text = "%d/%d" % [data.chp, data.hp]
            time_left = data.timeleft
            %timer.start(1)
            if data.attempts >= 3:
                %attempts.text = tr("UGLOBAL_BOSS_NO_ATTEMPTS")
            else:
                %join.enable()
                %attempts.text = tr("UGLOBAL_BOSS_LEFT_ATTEMPTS") % [3 - data.attempts]
        else:
            %timer.stop()
            if data.get("damage", 0):
                %claim.visible = !data.claimed
            %attempts.text = tr("UGLOBAL_BOSS_EVENT_HAS_ENDED")

func _on_join_pressed():
    if Server.Player.all_miscrits_dead():
        return Main.show_popup(tr("GHEAL_YOUR_MISCRITS_FIRST"))
    %join.disable()
    var res = await Server.create_global_boss_battle()
    var data = res["data"]
    if not res["success"]:
        if data.get("ended", false):
            load_info()
        Main.show_popup(tr("UGLOBAL_BOSS_BATTLE_STARTING_ERROR"))
    else:
        UiManager.spawn_battle(data["matchId"])


func _on_claim_pressed() -> void :
    %claim.toggle_loading()
    var res = await Server.rpc_call("claim_gb_reward", {}, true)
    if not res["success"]:
        Main.show_popup(tr("UGLOBAL_BOSS_CLAIM_REWARD_ERROR"))
        %claim.toggle_loading()
    else:
        Main.show_popup(tr("UGLOBAL_BOSS_CLAIM_REWARD_SUCCESS"), "Success")
        add_rewards(res["data"]["reward"])
        %claim.visible = false

func add_rewards(rewards: Dictionary):
    Server.Player.set_prop("platinum", Server.Player.platinum + rewards["platinum"])
    if rewards.get("hammer", null):
        var token = Item.new({"id": "stat_hammer", "name": "Stat Hammer", "desc": "Change the color of one stat on a Miscrit", "price": 150.0})
        Server.Player.update_inventory("items", token, rewards["hammer"])
    if rewards.get("swap", null):
        var token = Item.new({"id": "stat_swap", "name": "Stat Swap", "desc": "Swaps bonuses of a Miscrit's stats", "price": 60.0})
        Server.Player.update_inventory("items", token, rewards["swap"])
    if rewards.get("xp", null):
        Server.Player.update_inventory("items", Item.new({"id": "xp_token_1", "name": "Small XP Token", "desc": "Levels up a Miscrit to its 1st evolution", "price": 5.0}), rewards["xp"])
        Server.Player.update_inventory("items", Item.new({"id": "xp_token_2", "name": "Medium XP Token", "desc": "Levels up a Miscrit from its 1st to 2nd evolution", "price": 10.0}), rewards["xp"])
        Server.Player.update_inventory("items", Item.new({"id": "xp_token_3", "name": "Large XP Token", "desc": "Levels up a Miscrit from its 2nd to 3rd evolution", "price": 15.0}), rewards["xp"])
        Server.Player.update_inventory("items", Item.new({"id": "xp_token_4", "name": "Giant XP Token", "desc": "Levels up a Miscrit from its 3rd evolution to level 35", "price": 20.0}), rewards["xp"])


func _on_close_pressed() -> void :
    super._on_exit_pressed()

func _on_timer_timeout() -> void :
    %time_left.visible = time_left > 0
    if time_left > 86400:
        %time_left.text = tr("GTIME_LEFT") % Utils.format_time_left(time_left)
    else:
        %time_left.text = tr("GTIME_LEFT") % Utils.format_time_left_small(time_left)
    time_left -= 1


func _on_prizes_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/global_boss/global_boss_prizes.tscn").instantiate())
