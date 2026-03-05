extends Node
class_name MainUi

@onready var main_ui: Control = %main_ui
@onready var level = %level
@onready var miscrits_input_capture: HBoxContainer = %miscrits_input_capture
@onready var train_button = %train
@onready var go_back: HBoxContainer = %GoBack
@onready var settings: TextureButton = $main_ui / settings
@onready var sidebar: VBoxContainer = $main_ui / left / static / sidebar

@onready var warp: TextureButton = %warp
@onready var home: TextureButton = %home


@onready var lower: Control = %lower
@onready var upper: Control = %upper
@onready var left: Control = $main_ui / left

var currency_ids = {"platinum": 0, "gems": 1, "gold": 2}

var tween: Tween


func setup_location_header(text: String):
    var animation_player: AnimationPlayer = %location_header.get_node("AnimationPlayer")

    if animation_player.is_playing():
        animation_player.stop()

    %location_header.text = text
    animation_player.play("ready")

func kill_location_header():
    var animation_player: AnimationPlayer = %location_header.get_node("AnimationPlayer")
    animation_player.play("RESET")

func _ready() -> void :
    for input_capturer_parent in miscrits_input_capture.get_children():
        var input = input_capturer_parent.get_node("capturer")
        var index = input_capturer_parent.get_index()
        input.mouse_entered.connect(team_mouse_hover.bind(input_capturer_parent, true))
        input.mouse_exited.connect(team_mouse_hover.bind(input_capturer_parent, false))
        input.get_node("avatar").pressed.connect(open_train_menu.bind(index))

        input.get_node("avatar").mouse_entered.connect(team_avatar_hover.bind(input_capturer_parent, true))
        input.get_node("avatar").mouse_exited.connect(team_avatar_hover.bind(input_capturer_parent, false))

        input.get_node("heal").pressed.connect(_on_heal_pressed.bind(index))

func login_ready() -> void :
    UiManager.main_ui = self
    Server.Player.changed.connect(update_state)
    Server.Player.trait_unlocked.connect(check_traits)
    Server.Player.on_teleport.connect(_on_warp_pressed)
    update_state("level", Server.Player.level)
    update_miscrits()

    %friends_list.login_ready()
    %virtue_panel.login_ready()
    Notifications.login_ready()

    for button in sidebar.get_children():
        button.login_ready()

    for currency_panel in %currency.get_children():
        currency_panel.login_ready()

    unlock_warp()
    Server.Player.load_inventory()

    if !is_instance_valid(WorldManager.location_node):
        await WorldManager.enter_world_finished

    spawn_active_battle()

    if Server.Player.tutorial:
        return

    Notifications.display_announcement()
    %announcement.visible = true if Notifications.announcement else false
    if Server.Player.can_spin:
        _on_spin_pressed()

func team_avatar_hover(node: Node, enter: bool):
    var team_ids = Server.Player.team
    var i = node.get_index()
    if enter:
        if i <= team_ids.size() - 1:
            var hovered_miscrit = Server.Player.miscrits[team_ids[i]]
            if hovered_miscrit.ready_to_train():
                UiManager.spawn_tooltip(tr("GCLICK_TO_TRAIN"))
    else:
        UiManager.delete_tooltip()

func team_mouse_hover(node: Node, enter: bool):
    var capturer_node = node.get_node("capturer")
    capturer_node.get_node("heal").visible = false
    var team_ids = Server.Player.team
    var i = node.get_index()
    if enter:
        if i <= team_ids.size() - 1:
            var tooltip = %miscrits.get_child(i).get_node("battle_container")
            var hovered_miscrit = Server.Player.miscrits[team_ids[i]]
            tooltip.setup(hovered_miscrit)
            if hovered_miscrit.chp < hovered_miscrit.stats.hp:
                capturer_node.get_node("heal").visible = true
                capturer_node.get_node("heal").mouse_filter = 1
    var ray_icon = %miscrits.get_child(int(node.name))
    ray_icon.call("_on_mouse_entered" if enter else "_on_mouse_exited", true)
    if i <= team_ids.size() - 1:
        ray_icon.get_node("battle_container").visible = enter
    capturer_node.size = Vector2(149, 94) if enter else Vector2(42, 42)


func open_train_menu(miscrit_id: int):
    var avatar: MiscritAvatar = %miscrits.get_child(miscrit_id)
    if !avatar.get_node("battle_container").visible:
        return
    miscrit_id = Server.Player.team[miscrit_id]
    var train: Train = load("res://scenes/train/train.tscn").instantiate()
    train.miscrit_id = miscrit_id
    Notifications.show_blocking_popup(train)
    for input_capturer_parent in miscrits_input_capture.get_children():
        team_mouse_hover(input_capturer_parent, false)


var transparency_tween: Tween
var last_animation: String = ""


func play(animation):
    if last_animation == animation:
        return
    %ui_hided_input_locker.visible = true if animation == "disappear" else false

    var _nodes_for_animation = %upper.get_children() + %lower.get_children()
    var alpha = 1.0 if animation == "appear" else 0.2
    if !is_instance_valid(transparency_tween):
        transparency_tween = create_tween()

        transparency_tween.parallel().tween_property(lower, "modulate:a", alpha, 0.2)
        transparency_tween.parallel().tween_property(left, "modulate:a", alpha, 0.2)

        transparency_tween.parallel().tween_property( %team_container, "modulate:a", alpha, 0.2)
        transparency_tween.parallel().tween_property( %miscripedia, "modulate:a", alpha, 0.2)
        transparency_tween.parallel().tween_property( %virtue_panel, "modulate:a", alpha, 0.2)
        transparency_tween.parallel().tween_property( %additional, "modulate:a", alpha, 0.2)

        for currency_panel in %currency.get_children():
            if currency_panel.get_node_or_null("group"):
                transparency_tween.parallel().tween_property(currency_panel.get_node("group"), "self_modulate:a", alpha, 0.2)

    if is_instance_valid(transparency_tween):
        await transparency_tween.finished
        transparency_tween = null
        last_animation = animation


func update_state(type: String, value: Variant):
    match type:
        "team":
            update_miscrits()
        "level":
            %level_value.text = str(value)
            %level_value.update()
            flash_level()
        _:
            return

func check_traits():
    unlock_warp()
    flash_level()

func unlock_warp():
    if Server.Player.left_traits.has(300):
        %warp.visible = true
        %home.visible = false
    else:
        %warp.visible = false
        %home.visible = true

func flash_level():
    for level_key in Constants.traits.keys():
        if Server.Player.level >= level_key and !(Server.Player.left_traits.has(level_key) or Server.Player.right_traits.has(level_key)):
            start_flashing_level()
            return
    stop_flashing_level()

func update_miscrits():
    var team_ids = Server.Player.team
    var team: Array[PlayerMiscrit] = []
    for id in team_ids:
        var miscrit = Server.Player.miscrits[id]
        team.append(miscrit)

    var ready_to_train: bool = false
    for i in range(4):
        var avatar: MiscritAvatar = %miscrits.get_child(i)
        if i <= team.size() - 1:
            avatar.setup(team[i], false)
            var is_ready = avatar.toggle_flash()
            if is_ready:
                ready_to_train = true
        else:
            avatar.empty()

    if ready_to_train:
        train_button.start_flashing()
    else:
        train_button.stop_flashing()


var ui_visible: bool = true

func change_ui_visibility(is_visible: bool = false) -> void :
    if is_visible == ui_visible:
        return
    var _tween: Tween = create_tween()

    if is_visible:
        _tween.parallel().tween_property(lower.get_node("static"), "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN)
        _tween.parallel().tween_property(upper.get_node("static"), "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN)
        _tween.parallel().tween_property(left.get_node("static"), "position:x", 0.0, 0.2).set_ease(Tween.EASE_IN)
    else:
        _tween.parallel().tween_property(lower.get_node("static"), "position:y", 110, 0.2).set_ease(Tween.EASE_OUT)
        _tween.parallel().tween_property(upper.get_node("static"), "position:y", -110, 0.2).set_ease(Tween.EASE_OUT)
        _tween.parallel().tween_property(left.get_node("static"), "position:x", -120, 0.2).set_ease(Tween.EASE_OUT)

    ui_visible = is_visible


func _on_inventory_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/inventory/inventory.tscn").instantiate())


func _on_level_mouse_entered() -> void :
    level.modulate = Color(1.2, 1.2, 1.2)


func _on_level_mouse_exited() -> void :
    level.modulate = Color(1, 1, 1)


func _on_level_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/level/level.tscn").instantiate())


func _on_team_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/team/team.tscn").instantiate())


func _on_heal_pressed(index: int):
    var team_id = Server.Player.team[index]
    var miscrit = Server.Player.miscrits[team_id]
    if Server.Player.platinum < 1:
        await Main.show_popup(tr("UMAIN_UI_NOT_ENOUGH_PLAT_TO_HEAL_MISCRIT") % miscrit.get_name())
        return
    Main.show_popup(
        tr("UMAIN_UI_HEAL_MISCRIT_FOR_1_PLAT") % miscrit.get_name(), tr("GCONFIRM"), tr("GYES"), 
        true, null, _on_heal_confirm.bind(index)
    )

func _on_heal_confirm(index: int):
    var team_id = Server.Player.team[index]
    var miscrit = Server.Player.miscrits[team_id]
    UiManager.block_all_inputs("heal")
    var res = await Server.rpc_call("heal_miscrit", {"miscritId": miscrit.id}, true)
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_FAILED_TO_HEAL_MISCRIT") % miscrit.get_name())
    else:
        miscrit.chp = 969
        Server.Player.set_prop("team", Server.Player.team)
        Server.Player.set_prop("platinum", Server.Player.platinum - 1)
    UiManager.release_inputs_block("heal")


func spawn_active_battle():
    if not Server.Player.active_battle:
        return
    UiManager.block_all_inputs("active_battle")
    Server.current_battle_id = Server.Player.active_battle
    await ScreenTransition.screen_transition(1)
    Loader.add_scene_to_load("res://scenes/battle/battle.tscn", 1, false)
    UiManager.release_inputs_block("active_battle")

func check_map_enabled():
    var area = Server.Player.area.name
    var location = Server.Player.location.name

    if ResourceLoader.exists("res://assets/scenes/maps/%s.png" % [area]):
        %map.enable()
    else:
        %map.disable()

    if location in ["mansion", "hidden_forest", "shack"]:
        %location_capturable_info.visible = true
        %map.visible = false
    else:
        %location_capturable_info.visible = false
        %map.visible = true

func _on_location_capturable_info_pressed():
    var location_capturable_info = load("res://scenes/popup/location_capturable_info.tscn").instantiate()
    UiManager.add_node_to_ui(location_capturable_info)
    var location_name_to_proper_name: Dictionary = {"mansion": "Mansion", "hidden_forest": "Hidden Forest", "shack": "Shack"}
    var location_name: String = Server.Player.location.name
    var area_id: int = Server.Player.area.id
    location_capturable_info.setup(location_name_to_proper_name[location_name], area_id)


func _on_map_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/popup/minimap.tscn").instantiate())


func _on_add_friend_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/popup/add_friend.tscn").instantiate())


func _on_spin_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/daily_spin/daily_spin.tscn").instantiate())


func _on_get_miscrits_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/pediashop/pediashop.tscn").instantiate())


func toggle_go_back(on: bool, friend: Variant = null):
    go_back.visible = on
    %lower_block.visible = on
    if on:
        warp.visible = false
        home.visible = false
    else:
        warp.visible = Server.Player.left_traits.has(300)
        home.visible = !Server.Player.left_traits.has(300)
    if on:
        go_back.setup(friend)

func finish_tutorial_step():
    var tutorial_node = get_tree().get_root().get_node_or_null("tutorial")
    if tutorial_node:
        tutorial_node.finish_step()
        return true
    return false


func _on_daily_quest_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/daily_quests/daily_quests.tscn").instantiate())

func _on_warp_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/teleport/teleport.tscn").instantiate())

func _on_home_pressed() -> void :
    var location: String = Utils.get_previous_home()

    Main.show_popup(
        tr("RETURN_TO_VOLCANO_ISLAND" if location == "vi_town" else "RETURN_TO_SUNFALL_KINGDOM"), 
        tr("GARE_YOU_SURE"), 
        tr("GYES"), true, tr("GNO"), 
        func(): WorldManager.update_user_location(location, 1), 
        func(): return
    )

func start_flashing_level():
    stop_flashing_level()
    tween = create_tween().set_loops()
    tween.tween_property(level, "modulate", Color(1.7, 1.7, 1.7, 1.0), 0)
    tween.tween_property(level, "modulate", Color.WHITE, 1.0)


func stop_flashing_level():
    if tween:
        tween.kill()
    level.modulate = Color.WHITE
    tween = null

func fadeout():
    %color_fill.visible = true
    %color_fill.modulate.a = 1.0
    await UiTweenAnimator.node_fadeout_alpha( %color_fill)
    %color_fill.visible = false

func flash_screen(color: Color, enter: float, wait: float, exit: float) -> void :
    var flash_node: ColorRect = %flash
    if flash_node.visible:
        return
    flash_node.visible = true

    flash_node.color = color
    flash_node.color.a = 0.0
    var flash_tween: Tween = create_tween()
    flash_tween.tween_property(flash_node, "color:a", 1.0, enter)
    flash_tween.tween_property(flash_node, "color:a", 0.0, exit).set_delay(wait)
    await flash_tween.finished

    flash_node.visible = false

func _on_announcement_pressed() -> void :
    Notifications.display_announcement(true)


func _on_campaign_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/campaign/campaign.tscn").instantiate())
    return


func _on_global_boss_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/global_boss/global_boss.tscn").instantiate())
    return


func _on_spectate_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/collections/collections.tscn").instantiate())
    return


func _on_event_pressed() -> void :
    Notifications.show_blocking_popup(load("res://scenes/event/event.tscn").instantiate())
    return


func _on_code_pressed() -> void :
    if Server.Player.level < 100:
        Main.show_popup("You need to be at least level 100 to claim codes!")
        return
    Notifications.show_blocking_popup(load("res://scenes/popup/redeem.tscn").instantiate())
