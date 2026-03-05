extends Node

var location_node = null
var mouse_entered_object = null
var clicked_object = null
var loading_lock = false

var player_movement_lock = 0
var player = null
var world_mouse = null

signal enter_world
signal enter_world_finished
signal exit_world
signal _world_enter_tree
signal player_ready


func _ready():
    RenderingServer.set_default_clear_color(Color(0, 0, 0, 1))
    enter_world.connect(on_enter_world)
    exit_world.connect(on_exit_world)


func on_enter_world():
    get_tree().get_root().move_child(Ui, get_tree().get_root().get_child_count())
    Ui.check_map_enabled()


func on_exit_world():
    UiManager.delete_dialogue()


func user_want_search(object):
    if player_movement_lock == 0:
        if !player.allow_click:
            return
        player.searching_object = object
        player.new_target_search(object.position)
        await player.staying
        if !move_locked():
            acquire_move_lock()
            if object.check_user_entered():
                if player.searching_object == object:
                    Ui.finish_tutorial_step()
                    if Server.Player.all_miscrits_dead():
                        release_move_lock()
                        return Ui.setup_location_header(tr("GHEAL_YOUR_MISCRITS_FIRST"))
                    search_object()
            release_move_lock()

var has_battle_result = false
var battle_result = null
var search_complete = false

func search_object():
    if player.is_searching:
        return
    WorldManager.acquire_move_lock()
    has_battle_result = false
    battle_result = null
    search_complete = false
    UiManager.block_all_inputs("searching")

    var searching_object = player.searching_object
    if not is_instance_valid(searching_object):
        UiManager.release_inputs_block("searching")
        WorldManager.release_move_lock()

    player.search_completed.connect(
        func():
            search_complete = true
            if has_battle_result:
                setup_battle(battle_result, searching_object), 
        CONNECT_ONE_SHOT
    )


    player.search()
    battle_result = await Server.create_wild_battle(searching_object.get_index())
    has_battle_result = true


    if search_complete:
        setup_battle(battle_result, searching_object)
    WorldManager.release_move_lock()

func setup_battle(res: Dictionary, searching_object):
    var cd_time: float = 21 if Server.Player.left_traits.has(100) else 31
    var data = res["data"]
    if not res["success"]:
        UiManager.release_inputs_block("searching")
        if data.get("cooldown", false):
            Ui.setup_location_header(tr("GWORLD_COMEBACK_LATER"))
        elif data.get("disabled", false):
            Ui.setup_location_header(tr("GSERVER_UNDER_MAINTENANCE"))
        elif data.get("limit", false):
            Ui.setup_location_header(tr("GWORLD_DAILY_LIMIT_REACHED"))
        elif data.get("drop", false):
            searching_object.cooldown_timestamp = Time.get_unix_time_from_system() + cd_time
            WorldManager.spawn_world_drop(data.drop, searching_object)
        else:
            Ui.setup_location_header(tr("GWORLD_HARVEST_FAILED"))
    else:
        searching_object.cooldown_timestamp = Time.get_unix_time_from_system() + cd_time
        Server.current_battle_id = data["matchId"]
        await ScreenTransition.screen_transition(1)
        Loader.add_scene_to_load("res://scenes/battle/battle.tscn", 1, false)

func acquire_move_lock():
    player_movement_lock += 1


func release_move_lock():
    player_movement_lock -= 1


func reset_move_lock():
    player_movement_lock = 0


func move_locked():
    return player_movement_lock != 0


func world_mouse_enter(_object, text):
    if move_locked():
        return
    if is_instance_valid(world_mouse):
        world_mouse.queue_free()
    _object.get_node("Sprite2D").modulate = Color(1.2, 1.2, 1.2)
    if is_instance_valid(_object.get_node("Sprite2D").material):
        _object.get_node("Sprite2D").material.set_shader_parameter("modulate_color", Color(1.2, 1.2, 1.2, 1.2))
    mouse_entered_object = _object
    var new: CommonTooltip = load("res://scenes/common_ui/tooltips/common_tooltip.tscn").instantiate()
    Ui.add_child(new)
    new.screensize = get_viewport().get_visible_rect().size
    new.spawn(text)
    Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
    world_mouse = new

func world_mouse_exit():
    if is_instance_valid(world_mouse):
        world_mouse.exit()
    if is_instance_valid(mouse_entered_object):
        mouse_entered_object.get_node("Sprite2D").modulate = Color(1, 1, 1)
        if is_instance_valid(mouse_entered_object.get_node("Sprite2D").material):
            mouse_entered_object.get_node("Sprite2D").material.set_shader_parameter("modulate_color", Color(1, 1, 1, 1))
    mouse_entered_object = null
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func object_mouse_exit(node):
    if is_instance_valid(mouse_entered_object):
        if mouse_entered_object == node:
            WorldManager.world_mouse_exit()


func get_location_scene_path(location: String, area: String) -> String:
    return "res://scenes/world/locations/scenes/%s/%s.tscn" % [location, area]

func get_special_data(location: String, area: String):
    return Constants.special_data[location][area]

func lock_player_while_update_location_rpc_active():
    WorldManager.acquire_move_lock()
    while Server.active_rpcs.has("update_location"):
        await Utils.sleep(0.1)
    WorldManager.release_move_lock()

func update_user_location(
    location: String, areaId: int, spawn_point: String = "none", from = "world", ignore_rpc: bool = false
) -> void :

    if loading_lock:
        return
    var previous_location_id: int = Server.Player.location.id
    var tutorial = check_for_tutorial()
    var area_name = Constants.locations_additional[location][areaId]
    var path: String = get_location_scene_path(location, area_name)
    if from == "world":
        if tutorial:
            return
        LocalData.update_previous_location_id(previous_location_id)
        UiManager.block_all_inputs("updating_location")
        WorldManager.acquire_move_lock()
        loading_lock = true
        location_node = null

        if not ignore_rpc:
            await lock_player_while_update_location_rpc_active()
            Server.update_location(location, areaId)
        Loader.add_scene_to_load(path)
    else:
        Loader.add_scene_to_load_additional(path)

    await _world_enter_tree
    if tutorial:
        location_node.cut_scene_01_forest_new_player()
        enter_world_finished.emit()
        return
    var location_data: Dictionary = get_special_data(location, area_name)
    spawn_point = check_area_as_spawn_point(location_data, spawn_point)
    Ui.setup_location_header(tr(location_data["header"]))
    spawn_player(spawn_point, location_data)

    if area_name in ["house", "house2"]:
        location_node.player_house = true
    if from == "world":
        loading_lock = false
        UiManager.release_inputs_block("updating_location")
        WorldManager.release_move_lock()
    SoundManager.play_current_main()
    enter_world_finished.emit()


func check_for_tutorial() -> bool:
    return Server.Player.tutorial


func check_area_as_spawn_point(location_data: Dictionary, spawn_point: String) -> String:
    if location_data.get("area_as_spawn_point", false) and spawn_point == "none":
        var player_area_id = Server.Player.area.id
        if player_area_id != 1:
            spawn_point = "area%s" % [player_area_id]
    return spawn_point


func check_spawnpoint(spawn_point: String) -> void :
    if location_node.has_node("spawns/%s" % spawn_point):
        WorldManager.player.teleport(
            location_node.get_node("spawns/%s" % spawn_point).global_position
        )

func set_player_points(points_data: Dictionary) -> void :
    WorldManager.player.rotate_player(points_data["x"])
    WorldManager.player.change_side(points_data["y"])


func spawn_player(spawn_point: String, location_data: Dictionary):
    while !is_instance_valid(player):
        await player_ready
    check_spawnpoint(spawn_point)
    var points_data: Dictionary = location_data["points"][spawn_point]
    WorldManager.player.foot_step_path = location_data.get("base_footstep", "grass")
    WorldManager.player.rotate_player(points_data["x"])
    WorldManager.player.change_side(points_data["y"])
    WorldManager.player.enable_camera()


func load_friend_house(friend: Friend):
    Loader.add_scene_to_load("res://scenes/world/locations/scenes/village/house.tscn")
    await _world_enter_tree
    WorldManager.spawn_player("none", {"points": {"none": {"x": "r", "y": "back"}}, "base_footstep": "wood"})
    SoundManager.play_main("locations/village/house")
    Ui.toggle_go_back(true, friend)
    location_node.get_node("objects/BaseGoTo").disabled = true
    enter_world_finished.emit()


func add_avatar(config: Dictionary):
    if !location_node.name == "house":
        return
    var location_player_position_node = location_node.get_node("house_points/players")
    var node = load("res://scenes/world/player/friend_player.tscn").instantiate()
    location_player_position_node.add_child(node)
    node.get_node("%body").update_player_visual(config)
    node.position = location_player_position_node.get_child(0).position

func spawn_world_drop(drop: Dictionary, object) -> void :
    var node = load("res://scenes/world/base_objects/world_drop.tscn").instantiate()
    location_node.add_child(node)
    node.global_position = object.global_position
    node.setup(drop)
