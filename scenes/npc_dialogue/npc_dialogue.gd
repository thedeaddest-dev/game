extends Control

@onready var text_label: Label = $npc_dialogue / middle / vbox / text_margin / text
@onready var action_buttons: VBoxContainer = $npc_dialogue / middle / vbox / action_buttons / vbox
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var title: MultiLineLabel = $npc_dialogue / upper / header / title
@onready var npc_dialogue: VBoxContainer = $npc_dialogue
@onready var middle = $npc_dialogue / middle
@onready var lower: TextureRect = $npc_dialogue / lower

var display_name: String = ""
var npc_name: String = ""
var collector_quest: Dictionary
var final_scale: float = 1.0

func set_final_scale():
    final_scale = min(1.0 + ((1.0 - Settings.ui_zoom_scale)), 1.45)

func play_enter_animation():
    npc_dialogue.scale = Vector2(final_scale * 0.7, final_scale * 0.7)

    animation_player.play("enter")

    var tween: Tween = create_tween()
    tween.tween_property(npc_dialogue, "scale", Vector2(final_scale * 1.05, final_scale * 1.05), 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
    tween.tween_property(npc_dialogue, "scale", Vector2(final_scale, final_scale), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)

func play_exit_animation():
    npc_dialogue.scale = Vector2(final_scale, final_scale)

    animation_player.play("exit")

    var tween: Tween = create_tween()
    tween.tween_property(npc_dialogue, "scale", Vector2(final_scale * 1.05, final_scale * 1.05), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
    tween.tween_property(npc_dialogue, "scale", Vector2(0.0, 0.0), 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)

func spawn(_display_name: String, _npc_name: String, npc_node):
    set_final_scale()
    display_name = _display_name
    npc_name = _npc_name
    play_enter_animation()
    title.text = display_name
    title.update()

    var visible_rect_middle_x: float = get_viewport().get_visible_rect().size.x / 2
    var visible_rect_middle_y: float = get_viewport().get_visible_rect().size.y / 2

    var offset: Vector2 = Utils.get_npc_name_offset(npc_name)
    var coords_difference: Vector2 = npc_node.global_position - WorldManager.player.global_position
    var coords_with_offset: Vector2 = coords_difference + offset
    npc_dialogue.position = Vector2(visible_rect_middle_x + coords_with_offset.x, visible_rect_middle_y + coords_with_offset.y)

    if not npc_name in Constants.dialogue_data:
        HttpService.get_dialogue(self, npc_name)
    else:
        spawn_continue(npc_name)


func spawn_continue(npc: String):
    match npc:
        "The Wishing Well" when Time.get_unix_time_from_system() <= Server.Player.next_wish_sk:
            play(npc, "1")
        "VI Community Chest" when Time.get_unix_time_from_system() <= Server.Player.next_wish_vi:
            play(npc, "1")
        "Mt. Gemma Guard":
            if Server.Player.boss_achievements.get("nature_elementum", false):
                play(npc, "26")
            else:
                play(npc, "0")
        "Beach Guard":
            if Server.Player.boss_achievements.get("earth_elementum", false):
                play(npc, "6")
            else:
                play(npc, "0")
        "Mansion Guard":
            if Server.Player.boss_achievements.get("nature_elementum", false):
                play(npc, "0")
            else:
                play(npc, "6")
        "Cave Guard":
            if Server.Player.boss_achievements.get("earth_elementum", false):
                play(npc, "3")
            else:
                play(npc, "0")
        "Miscrit Collector", "VI Miscrit Collector":
            process_collector()
        "Giant Clawsickle":
            var timestamp = Time.get_unix_time_from_system()
            if timestamp > Server.Player.next_xmas:
                play(npc, "0")
            else:
                play(npc, "6")
        _:
            play(npc, "0")


func play(npc: String, id: String) -> void :
    var data: Dictionary = Constants.dialogue_data[npc]["data"][id]
    var dialogue_text = ctr.get_dialogue_text(npc, id, data["text"])
    dialogue_text = dialogue_text.replace("{username}", Server.Player.get_display_name())
    if "MISCRIT_NAME" in dialogue_text:
        dialogue_text = dialogue_text.replace("MISCRIT_NAME", Server.MiscritDict[int(collector_quest.m_id)].names[0])
    var choices: Array = data["choices"]
    await get_tree().process_frame
    var resize = await get_text_size(dialogue_text, choices, npc, id)
    animate(resize)
    Main.children_clear(action_buttons)

    text_label.text = dialogue_text
    if animation_player.is_playing():
        await animation_player.animation_finished
    animation_player.play("play")
    await animation_player.animation_finished

    for choice_index in choices.size():
        var button_data = choices[choice_index]
        var button_node = load("res://scenes/npc_dialogue/action_button.tscn").instantiate()
        button_node.text = ctr.get_dialogue_choice_text(npc, id, choice_index, button_data["text"])
        action_buttons.add_child(button_node)
        button_node.animation_player.play("appear")
        button_node.pressed.connect(button_node_pressed.bind(button_data["data"]))
        await button_node.animation_player.animation_finished


func animate(resize):
    var tween = create_tween()
    tween.tween_property(middle, "size:y", resize, 0.8).set_trans(Tween.TRANS_CUBIC)


func _on_middle_resized() -> void :
    if is_instance_valid(lower):
        lower.position.y = middle.size.y + 20


func get_text_size(dialogue_text: String, choices: Array, npc: String, id: String):
    var buttons = %test_buttons
    var text_node = %test_text
    Main.children_clear(buttons)

    text_node.text = dialogue_text
    for choice_index in choices.size():
        var button_data = choices[choice_index]
        var button_node = load("res://scenes/npc_dialogue/action_button.tscn").instantiate()
        button_node.text = ctr.get_dialogue_choice_text(npc, id, choice_index, button_data["text"])
        buttons.add_child(button_node)

    await get_tree().create_timer(0.05).timeout
    return %middle_size_tester.size.y


func button_node_pressed(data: Dictionary):
    if "goto" in data:
        var goto: String = data["goto"]
        if goto.is_valid_int():
            play(npc_name, goto)
        elif goto == "exit":
            exit()
        elif goto is String:
            var _func = get(data["goto"])
            if _func and _func is Callable:
                _func.call()
        else:
            printerr("something went wrong - %s " % [data])

    elif "goto_if" in data:
        var goto_if: Dictionary = data["goto_if"]

        var goto
        if "boss" in goto_if["condition"]:
            if Server.Player.boss_achievements.get(goto_if["condition"]["boss"], false):
                goto = goto_if["if"]
            else:
                goto = goto_if["else"]

        if goto.is_valid_int():
            play(npc_name, goto)
        elif goto == "exit":
            exit()
        elif goto is String:
            var _func = get(goto)
            if _func and _func is Callable:
                _func.call()
        else:
            printerr("something went wrong - %s " % [data])


func scene_popup(type: String, block: bool = true):
    exit()
    var scene = load("res://scenes/%s" % type).instantiate()
    if block:
        Notifications.show_blocking_popup(scene)
    else:
        UiManager.add_node_to_ui(scene)
    return scene


func heal_miscrits():
    if Server.Player.virtue < 10:
        play(npc_name, "7")
        return
    elif Server.Player.all_miscrits_healthy():
        play(npc_name, "9")
        return
    Server.heal()
    exit()


func wishing_well():
    Server.make_wish()
    exit()

func community_chest():
    Server.make_wish(true)
    exit()

func relic_shop():
    var shop: Shop = scene_popup("shop/shop.tscn")
    shop.setup("Relics")


func item_shop():
    var shop: Shop = scene_popup("shop/shop.tscn")
    shop.setup("Item")


func item_shop_sell():
    var shop: Shop = scene_popup("shop/shop.tscn")
    shop.setup("Item", "sell")


func miscrit_shop():
    var shop: Shop = scene_popup("shop/shop.tscn")
    shop.setup("Miscrit")


func platinum_arena():
    if Server.Player.team.size() != 4:
        play(npc_name, "9")
        return
    if not Server.Player.all_miscrits_maxed():
        play(npc_name, "9")
        return
    else:
        scene_popup("arenas/platinum_arena.tscn")


func daily_arena():
    if Server.Player.team.size() != 4:
        play(npc_name, "9")
        return
    if not Server.Player.all_miscrits_maxed():
        play(npc_name, "9")
        return
    else:
        scene_popup("arenas/daily_arena.tscn")

func battle_arena():
    if Server.Player.team.size() != 4:
        play(npc_name, "17")
        return
    else:
        scene_popup("arenas/battle_arena.tscn")

func random_arena():
    if Server.Player.level < 100:
        play(npc_name, "10")
        return
    else:
        scene_popup("arenas/random_arena.tscn")

func duel_player():
    scene_popup("popup/create_duel.tscn")

func breed():
    scene_popup("breed/breed.tscn")

func travel_agency():
    scene_popup("travel_agency/travel_agency.tscn")

func process_collector():
    collector_quest = await Server.get_collector_quest()

    if not collector_quest.completed:
        if collector_quest.get("reset", false):
            play(npc_name, "0")
        else:
            play(npc_name, "11")
    else:
        play(npc_name, "15")

func quest_turn_in():
    await UiManager.block_all_inputs("collector")
    var m_id = collector_quest.m_id
    var found = false
    var team_id = -1
    for m in Server.Player.team:
        var miscrit = Server.Player.miscrits[m]
        found = miscrit.mId == m_id and miscrit.get_rating_sum() <= 14 and miscrit.level == 1
        if found:
            team_id = miscrit.id
            break

    if Server.Player.team.size() == 1:
        play(npc_name, "18")
    elif not found:
        play(npc_name, "16")
    else:
        var res = await Server.rpc_call("finish_collector_quest", {"mid": team_id}, true)
        if not res["success"]:
            play(npc_name, "17")
        else:
            Server.Player.release(team_id)
            Server.Player.set_prop("team", Server.Player.team)
            Server.Player.set_prop("miscrits", Server.Player.miscrits)
            play(npc_name, "12")

    UiManager.release_inputs_block("collector")

func claim_collector_reward():
    Notifications.show_notification({"notif": {"persistent": false}, "data": {"type": "Daily", "currency": "platinum", "amount": 4}, "type": "currency_reward"})
    exit()

func initiate_battle():
    if Server.Player.all_miscrits_dead():
        Ui.setup_location_header(tr("GHEAL_YOUR_MISCRITS_FIRST"))
        return await exit()
    UiManager.block_all_inputs("dialogue")
    var res = await Server.create_boss_battle(npc_name)
    if not res["success"]:
        Ui.setup_location_header(tr("GFAILED_TO_ENTER_BATTLE"))
        UiManager.release_inputs_block("dialogue")
    else:
        Server.current_battle_id = res["data"]["matchId"]
        await ScreenTransition.screen_transition(1)
        Loader.add_scene_to_load("res://scenes/battle/battle.tscn", 1, false)
    exit()

func view_collections():
    scene_popup("collections/collections.tscn")

func travel_vi():
    WorldManager.update_user_location("vi_town", 1)
    exit()

func travel_sk():
    WorldManager.update_user_location("village", 1, "vi_town")
    exit()

func collect_xmas_present():
    Server.make_xmas_wish()
    exit()

func trigger_vi_intro_nox_talk():
    LocalData.add_one_time_event("vi_intro_nox_talk")
    exit()

func exit():
    if animation_player.is_playing():
        return
    Utils.get_talk_achievement_for_npc_name(npc_name)
    play_exit_animation()
    await animation_player.animation_finished
    UiManager.delete_dialogue()
