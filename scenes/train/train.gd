extends Control
class_name Train

@export var miscrit_id: int = -1
@export var filters: bool = true

@onready var team: TrainingTeamContainer = %Team
@onready var non_team: NonTeamContainer = %NonTeam

@onready var team_container: VBoxContainer = %Team / team_container
@onready var nonteam_container: VBoxContainer = %NonTeam / nonteam_container
@onready var image: MiscritSprite = %miscrit
@onready var max_level: Label = %MaxLevel
@onready var train_buttons: HBoxContainer = %TrainButtons
@onready var train_cost: Label = %train_cost
@onready var evolve_cost: Label = %evolve_cost
@onready var bgimage: TextureRect = %bgimage
@onready var abilities_panel: TrainingAbilities = %AbilitiesPanel
@onready var stats_panel: TrainingStats = %StatsPanel
@onready var training_options: TrainingOptions = %TrainingOptions
@onready var relics: VBoxContainer = %relics
@onready var alt_relics: Control = %alt_relics
@onready var switches: Control = %switchers
@onready var training_relics: TrainingRelics = %training_relics
@onready var relic_miscrit: TrainingMiscritContainer = %RelicMiscrit
@onready var filters_animation_player: AnimationPlayer = %FiltersAnimationPlayer

@onready var train_button = %TrainButton
@onready var evolve_button = %EvolveButton
@onready var train_tooltip = %train_tooltip
@onready var evolve_tooltip = %evolve_tooltip

@onready var all_ids: Array[int] = Server.Player.miscrits.keys()

var selected_miscrit: PlayerMiscrit
var selected_node: TrainingMiscritContainer
var xp_token: Variant
var stat_hammer: Variant

const level_up_scene: String = "res://scenes/train/level_up.tscn"
const evolved_scene: String = "res://scenes/train/evolved.tscn"
const abilities_scene: String = "res://scenes/train/new_abilities.tscn"
var fav_icon = load("res://assets/scenes/train/FavOff.png")
var fav_on_icon = load("res://assets/scenes/train/FavOn.png")

var page = 0

func _ready() -> void :
    SoundManager.play_once("ui/menu_expand")
    for node in get_all_miscrit_buttons():
        node.pressed.connect(miscrit_pressed.bind(node))

    Server.Player.rename_event.connect(_on_evolve_continue)
    Server.Player.release_event.connect(_on_release)
    Server.Player.rebonus_event.connect(_on_rebonus)

    team.setup_team()
    non_team.setup_nonteam()

    %up.pressed.connect(non_team.change_page.bind("up"))
    %down.pressed.connect(non_team.change_page.bind("down"))

    %left.pressed.connect(abilities_panel.change_page.bind("left"))
    %right.pressed.connect(abilities_panel.change_page.bind("right"))
    %filter_button.visible = filters

    if miscrit_id == -1:
        select_miscrit_node(team_container.get_child(0))
    else:
        set_preselected_miscrit(miscrit_id)

    for i in range(4):
        switches.get_child(i).pressed.connect(_on_switch_pressed.bind(i))
        relics.get_child(i).pressed.connect(_on_relic_pressed.bind(i))
        alt_relics.get_child(i).pressed.connect(_on_alt_relic_pressed.bind(i, true))

    UiManager.animate_ui_scene_appear( %Train)
    SoundManager.play_main("train")

func set_preselected_miscrit(_miscrit_id: int):
    for node in get_all_miscrit_buttons():
        if node.visible and node.miscrit.id == _miscrit_id:
            select_miscrit_node(node)
            return
    select_miscrit(Server.Player.miscrits[_miscrit_id])

func _on_relic_pressed(id: int):
    if id + 1 > selected_miscrit.relic_slots:
        return
    %AnimationPlayer.play("spawn_relics")
    relic_miscrit.update(selected_miscrit)
    training_relics.setup(id, selected_miscrit)
    for i in range(4):
        var child = relics.get_child(i)
        child.toggle(i == id)
        child.toggle_select(i == id, false)
        alt_relics.get_child(i).visible = i == id
        switches.get_child(i).visible = false
        if i == id:
            child.pressed.connect(_on_alt_relic_pressed.bind(id, false))
            child.pressed.disconnect(_on_relic_pressed)
            if selected_miscrit.relics[i] != null and selected_miscrit.alt_relics[i] != null:
                switches.get_child(i).visible = true

func _on_alt_relic_pressed(id: int, alt: bool):
    var relic = relics.get_child(id)
    var alt_relic = alt_relics.get_child(id)
    if alt and alt_relic.selected:
        _on_relic_cancel_pressed()
        return
    elif !alt and relic.selected:
        _on_relic_cancel_pressed()
        return

    relic.toggle_select( !alt)
    alt_relic.toggle_select(alt)
    training_relics.alt = alt


func _on_relic_equip():
    _on_relic_cancel_pressed()
    if %AnimationPlayer.is_playing():
        await %AnimationPlayer.animation_finished
    select_miscrit(selected_miscrit)


func _on_relic_cancel_pressed() -> void :
    for i in range(4):
        var relic: RelicSlot = relics.get_child(i)
        var alt_relic: RelicSlot = alt_relics.get_child(i)
        if relic.pressed.is_connected(_on_alt_relic_pressed):
            relic.pressed.disconnect(_on_alt_relic_pressed)
            relic.pressed.connect(_on_relic_pressed.bind(i))
        relic.release()
        alt_relic.release()
    %AnimationPlayer.play("spawn_miscrits")
    await %AnimationPlayer.animation_finished
    for i in range(4):
        var switch_node = switches.get_child(i)
        switch_node.visible = false


func miscrit_pressed(node: TrainingMiscritContainer) -> void :
    for miscrit in get_all_miscrit_buttons():
        miscrit.select(false)
    select_miscrit_node(node)

var previous_miscrit_data_copy = {"id": -1, "level": -1}

func select_miscrit(miscrit: PlayerMiscrit):
    image.skip = false
    if previous_miscrit_data_copy["id"] != miscrit.id:
        image.setup(miscrit)
    elif previous_miscrit_data_copy["level"] != miscrit.level:
        image.skip = true
        image.setup(miscrit)
    else:
        pass

    selected_miscrit = miscrit
    previous_miscrit_data_copy["id"] = selected_miscrit.id
    previous_miscrit_data_copy["level"] = selected_miscrit.level

    max_level.visible = selected_miscrit.level == 35
    train_buttons.visible = selected_miscrit.level < 35
    %favorite.texture_normal = fav_on_icon if selected_miscrit.fav else fav_icon

    if !selected_miscrit.ready_to_train():
        %train.text = tr("UTRAIN_TRAIN")
        train_cost.visible = true
        train_cost.text = tr("UTRAIN_FOR_PRICE") % selected_miscrit.get_level_train_price()
        train_button.stop_flashing()
    else:
        %train.text = tr("UTRAIN_TRAIN_NOW")
        train_cost.visible = false
        train_button.start_flashing()

    if selected_miscrit.level >= 30:
        evolve_button.visible = false
        train_tooltip.position.x = 163.5
    else:
        evolve_button.visible = true
        train_tooltip.position.x = 75.5
        evolve_cost.visible = !selected_miscrit.ready_to_evolve()
        evolve_cost.text = tr("UTRAIN_FOR_PRICE") % selected_miscrit.get_evo_train_price()
        if !evolve_cost.visible:
            evolve_button.start_flashing()
        else:
            evolve_button.stop_flashing()

    bgimage.texture = selected_miscrit.metadata.get_bg()
    abilities_panel.setup(selected_miscrit)
    stats_panel.setup(selected_miscrit)
    training_options.setup(selected_miscrit)
    train_tooltip.setup("Train", selected_miscrit, selected_miscrit.level >= 30)
    evolve_tooltip.setup("Evolve", selected_miscrit)

    setup_relics()
    setup_alt_relics()
    setup_token()
    activate_hammer()


func select_miscrit_node(node: TrainingMiscritContainer) -> void :
    node.select(true)
    selected_node = node
    select_miscrit(node.miscrit)


func setup_relics():
    var count = 0

    for i in selected_miscrit.relic_slots:
        var relic = selected_miscrit.relics.get(i, null)
        relics.get_child(i).setup(false, relic)
        count += 1

    while count < 4:
        relics.get_child(count).setup(true, null)
        count += 1

func setup_alt_relics():
    var count = 0

    for i in selected_miscrit.relic_slots:
        var relic = selected_miscrit.alt_relics.get(i, null)
        alt_relics.get_child(i).setup(false, relic)
        count += 1

    while count < 4:
        alt_relics.get_child(count).setup(true, null)
        count += 1

func activate_token(type: String):
    xp_token = Server.Player.get_token(type)
    %token_train.visible = xp_token.quantity > 0
    %token_train.texture_normal = load("res://assets/scenes/event/%s.png" % type)

func activate_hammer():
    stat_hammer = Server.Player.get_token("stat_hammer")
    %stat_hammer.visible = stat_hammer.quantity > 0


func setup_token():
    if selected_miscrit.level < 10:
        activate_token("xp_token_1")
    elif selected_miscrit.level < 20:
        activate_token("xp_token_2")
    elif selected_miscrit.level < 30:
        activate_token("xp_token_3")
    elif selected_miscrit.level != 35:
        activate_token("xp_token_4")
    else:
        xp_token = null
        %token_train.visible = false

func toggle_select():

    if not selected_miscrit:
        return
    for miscrit in get_all_miscrit_buttons():
        if not miscrit.miscrit:
            continue
        if selected_miscrit.id == miscrit.miscrit.id:
            miscrit.select(true)
        else:
            miscrit.select(false)


func get_all_miscrit_buttons() -> Array:
    return team_container.get_children().slice(0, 4) + nonteam_container.get_children().slice(0, 6)


func spawn_level_up() -> LevelUp:
    var level_up: LevelUp = load(level_up_scene).instantiate()
    level_up.continue_btn.connect(_on_training_continue)
    await UiManager.add_node_to_ui(level_up)
    return level_up


func spawn_evolve() -> Evolved:
    var evolved: Evolved = load(evolved_scene).instantiate()
    evolved.continue_btn.connect(_on_evolve_continue)
    await UiManager.add_node_to_ui(evolved)
    return evolved


func spawn_abilities() -> NewAbilities:
    var abilities: NewAbilities = load(abilities_scene).instantiate()
    abilities.continue_btn.connect(_on_abilities_continue)
    await UiManager.add_node_to_ui(abilities)
    return abilities


func _on_rebonus(bonuses: Dictionary) -> void :
    var level_up = await spawn_level_up()
    level_up.setup_rebonus(selected_miscrit, bonuses)


func _on_train_pressed():
    if Server.Player.tutorial:
        _on_train_confirm()
    elif selected_miscrit.ready_to_train():
        _on_train_confirm()
    else:
        var cost = selected_miscrit.get_level_train_price()
        if cost > Server.Player.platinum:
            train_button.disabled = false
            return Main.show_popup(tr("UTRAIN_TRAIN_NOT_ENOUGH_PLAT") % selected_miscrit.get_name())
        Main.show_popup(
            tr("UTRAIN_TRAIN_ARE_YOU_SURE_TRAIN_FOR_PLAT") % [selected_miscrit.get_name(), cost], 
            tr("GCONFIRM"), tr("GYES"), true, tr("GNO"), _on_train_confirm, func(): return
        )

func _on_train_confirm():
    Ui.finish_tutorial_step()
    train_button.disabled = true
    var is_ready = selected_miscrit.ready_to_train()
    var cost = selected_miscrit.get_level_train_price()
    var from_level = selected_miscrit.level
    UiManager.block_all_inputs("train")
    var method = "plat_train"
    if is_ready:
        method = "xp_train"
    var res = await Server.rpc_call(method, {"miscritId": selected_miscrit.id, "currLevel": selected_miscrit.level}, true)
    if not res["success"]:
        Main.show_popup(tr("UTRAIN_TRAIN_FAILED"))
    else:
        var diff = selected_miscrit.train_stats(res["data"], 1)
        var level_up = await spawn_level_up()
        level_up.setup(selected_miscrit, diff, from_level)
        Server.Player.set_prop("platinum", Server.Player.platinum - cost)
    UiManager.release_inputs_block("train")
    train_button.disabled = false


func _on_evolve_pressed():
    if selected_miscrit.ready_to_evolve():
        _on_evolve_confirm()
    else:
        var cost = selected_miscrit.get_evo_train_price()
        if cost > Server.Player.platinum:
            train_button.disabled = false
            return Main.show_popup(tr("UTRAIN_EVOLVE_NOT_ENOUGH_PLAT") % selected_miscrit.get_name())
        Main.show_popup(
            tr("UTRAIN_EVOLVE_ARE_YOU_SURE_TRAIN_FOR_PLAT") % [selected_miscrit.get_name(), cost], 
            tr("GCONFIRM"), tr("GYES"), true, tr("GNO"), _on_evolve_confirm, func(): return
        )


func _on_evolve_confirm():
    evolve_button.disabled = true
    var is_ready = selected_miscrit.ready_to_evolve()
    var cost = selected_miscrit.get_evo_train_price()
    var from_level = selected_miscrit.level
    var levels = selected_miscrit.get_levels_to_evo()
    UiManager.block_all_inputs("evolve")
    var method = "plat_train"
    if is_ready:
        method = "xp_train"
    var res = await Server.rpc_call(method, {"miscritId": selected_miscrit.id, "evolve": true, "currLevel": selected_miscrit.level}, true)
    if not res["success"]:
        Main.show_popup(tr("UTRAIN_EVOLVE_FAILED"))
    else:
        var diff = selected_miscrit.train_stats(res["data"], levels)
        var level_up = await spawn_level_up()
        level_up.setup(selected_miscrit, diff, from_level)
        Server.Player.set_prop("platinum", Server.Player.platinum - cost)
    UiManager.release_inputs_block("evolve")
    evolve_button.disabled = false

func _on_token_train_pressed() -> void :
    Main.show_popup(
        "Are you sure you want to evolve %s with an XP token?" % selected_miscrit.get_name(), 
        "Confirm", "Yes", true, "No", _on_token_train_confirm, func(): return
    )

func _on_token_train_confirm():
    var from_level = selected_miscrit.level
    var levels = selected_miscrit.get_levels_to_evo()
    UiManager.block_all_inputs("evolve")
    var res = await Server.rpc_call("token_train", {"miscritId": selected_miscrit.id, "currLevel": selected_miscrit.level, "quantity": xp_token.quantity}, true)
    if not res["success"]:
        Main.show_popup(tr("UTRAIN_EVOLVE_FAILED"))
    else:
        Server.Player.update_inventory("items", xp_token, -1)
        var diff = selected_miscrit.train_stats(res["data"], levels)
        var level_up = await spawn_level_up()
        level_up.setup(selected_miscrit, diff, from_level)
    UiManager.release_inputs_block("evolve")


func _on_stat_hammer_pressed() -> void :
    var hammer_scene: StatHammer = load("res://scenes/popup/stat_hammer.tscn").instantiate()
    UiManager.add_node_to_ui(hammer_scene)
    hammer_scene.setup(selected_miscrit)

func _on_training_continue(from: int) -> void :
    var new_abilities = false
    for ability in selected_miscrit.metadata.abilities:
        if ability.level > from and ability.level <= selected_miscrit.level:
            new_abilities = true
            break

    if new_abilities:
        var abilities = await spawn_abilities()
        abilities.setup(selected_miscrit, from)
    else:
        _on_abilities_continue()


func _on_abilities_continue() -> void :
    if selected_miscrit.level % 10 == 0:
        var evolved = await spawn_evolve()
        evolved.setup(selected_miscrit)
    else:
        _on_evolve_continue()


func _on_evolve_continue() -> void :
    if !selected_node:
        select_miscrit(selected_miscrit)
    else:
        if selected_node.miscrit == selected_miscrit:
            select_miscrit_node(selected_node)
            selected_node.update(selected_miscrit)
        else:
            select_miscrit(selected_miscrit)
    selected_miscrit.mark_seen()
    selected_miscrit.mark_captured()
    Server.Player.set_prop("miscrits", Server.Player.miscrits)
    Server.Player.set_prop("team", Server.Player.team)


func _on_release():
    Server.Player.set_prop("team", Server.Player.team)
    Server.Player.set_prop("miscrits", Server.Player.miscrits)
    team.setup_team()
    non_team.setup_nonteam()
    select_miscrit_node(team_container.get_child(0))


func _on_exit_pressed() -> void :
    SoundManager.play_once("ui/menu_contract")
    await UiManager.animate_ui_scene_disappear( %Train)
    SoundManager.play_current_main()
    queue_free()


func _on_miscripedia_pressed():
    var miscripedia = load("res://scenes/miscripedia/miscripedia.tscn").instantiate()
    UiManager.add_node_to_ui(miscripedia)
    miscripedia._on_evo_click(selected_miscrit.metadata, selected_miscrit.get_evo(), true)


func _on_setting_pressed() -> void :
    training_options.visible = !training_options.visible


func _on_filter_button_on_toggle(on: bool) -> void :
    filters_animation_player.play("spawn" if on else "exit")


func _on_favorite_pressed() -> void :
    var title = tr("UFAVORITE_UNFAVORITE_HEADER" if selected_miscrit.fav else "UFAVORITE_FAVORITE_HEADER")
    var message = tr("UFAVORITE_FAVORITE_POPUP_TEXT")
    if selected_miscrit.fav:
        message = tr("UFAVORITE_UNFAVORITE_POPUP_TEXT")

    Main.show_popup(
        message % selected_miscrit.get_name(), 
        title, 
        tr("GYES"), 
        true, 
        tr("GNO"), 
        _on_favorite_confirm, 
        func(): return
    )

func _on_favorite_confirm():
    UiManager.block_all_inputs("fav")
    var res = await Server.rpc_call("fav_miscrit", {"ids": [selected_miscrit.id], "fav": !selected_miscrit.fav}, true)
    if not res["success"]:
        Main.show_popup(tr("UFAVORITE_FAILED"))
    else:
        if !selected_miscrit.fav:
            SoundManager.play_once("world_sfx/wishing_well")
        selected_miscrit.fav = !selected_miscrit.fav
        _on_evolve_continue()
    UiManager.release_all_inputs_block()

func _on_switch_pressed(id: int):
    var alt_relic = selected_miscrit.alt_relics[id]
    Main.show_popup(
        "Are you sure you want to set %s as the active relic?\n\nThis relic will be used in battles" % alt_relic.name, 
        "Confirm", "Yes", true, "No", _on_switch_confirm.bind(id), func(): return
    )

func _on_switch_confirm(id: int):
    UiManager.block_all_inputs("switch")
    var res = await Server.rpc_call("switch_relic", {"miscritId": selected_miscrit.id, "slot": id + 1}, true)
    if not res["success"]:
        Main.show_popup("Failed to set active relic")
    else:
        selected_miscrit.switch_relic(id)
        _on_relic_equip()
    UiManager.release_all_inputs_block()

func _on_favorite_mouse_entered() -> void :
    %favorite.modulate = Color(1.2, 1.2, 1.2)


func _on_favorite_mouse_exited() -> void :
    %favorite.modulate = Color(1.0, 1.0, 1.0)


func _on_token_train_mouse_entered() -> void :
    %token_train.modulate = Color(1.2, 1.2, 1.2)

func _on_token_train_mouse_exited() -> void :
    %token_train.modulate = Color(1.0, 1.0, 1.0)


func _on_stat_hammer_mouse_entered() -> void :
    %stat_hammer.modulate = Color(1.2, 1.2, 1.2)


func _on_stat_hammer_mouse_exited() -> void :
    %stat_hammer.modulate = Color(1.0, 1.0, 1.0)
