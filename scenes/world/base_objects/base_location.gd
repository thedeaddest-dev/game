extends Node2D
class_name BaseLocation

@onready var npc: Node2D = $npc

var player_house: bool = false


func cut_scene_01_forest_new_player():
    var tutorial = load("res://scenes/tutorial.tscn").instantiate()
    get_tree().get_root().add_child(tutorial)

var ylil_nosaj_defeated_at_start: bool = Server.Player.boss_achievements.get("ylil_nosaj", false)
func check_for_cut_scene_after_winning_boss():
    if not ylil_nosaj_defeated_at_start and Server.Player.boss_achievements.get("ylil_nosaj", false):
        cut_scene_02_shack_basement_boss_defeated()

func cut_scene_02_shack_basement_boss_defeated():
    var area = Server.Player.area.name
    var location = Server.Player.location.name
    if not area == "floor2" or not location == "shack":
        return
    var npc_node = npc.get_node("queue_free_if_requirement_met/ylil_nosaj")
    var target_node: Marker2D = npc_node.get_node("target")
    if WorldManager.player.global_position.distance_to(target_node.global_position) >= 50:
        WorldManager.player.teleport(target_node.global_position)
        WorldManager.player.look_at_position(target_node.global_position)
    WorldManager.acquire_move_lock()

    while Notifications.is_busy():
        await get_tree().process_frame

    UiManager.block_all_inputs("cutscene")


    var anim = npc_node.get_node("AnimationPlayer")
    await anim.animation_finished
    SoundManager.fadeout_main(2.0)
    anim.play("death")
    SoundManager.play_once("world_sfx/cut_scene_shack_basement_boss_defeat", "World")
    WorldManager.player.drag_camera(15, 50, 0.07)
    await Utils.sleep(3.0)
    Ui.flash_screen(Color.WHITE, 0.7, 0.8, 0.5)
    await anim.animation_finished

    await Utils.sleep(1.5)
    UiManager.release_all_inputs_block()
    WorldManager.release_move_lock()
    SoundManager.play_shack_basement_boss_defeated()

    UiManager.add_dialogue("Ghost of Ylil Nosaj", "Ylil Nosaj Defeated", npc_node)

func _enter_tree() -> void :
    WorldManager.location_node = self
    WorldManager._world_enter_tree.emit()
    SoundManager.mute_bus("World", Settings.settings.get("sfx", false))
    Server.Player.achievements_loaded.connect(check_for_cut_scene_after_winning_boss)

func fadein_world():
    self.visible = true
    Ui.visible = true
    Ui.fadeout()

func _ready() -> void :
    Ui.visible = true
    WorldManager.enter_world.emit()
    await Utils.sleep(0.2)
    house_check()
    Server.Player.changed.connect(_on_team_change)


func _on_team_change(type: String, _value: Variant):
    if type == "team" and player_house:
        house_reset()
        house_check()


func house_reset():
    if self.name != "house" or !player_house:
        return
    for node in get_node("miscrits").get_children():
        node.queue_free()
    for node in get_node("miscrits").get_children():
        node.queue_free()


func house_check():
    if !player_house:
        return

    var spawn_trophies: bool = false
    if self.name == "house":
        spawn_trophies = true
    elif self.name == "house2":
        pass
    else:
        return

    var all_miscrits = Server.Player.sort_miscrits().values()
    var misc_miscrits = all_miscrits.filter(
        func(miscrit): return miscrit.id not in Server.Player.team
    )

    var team: Array[PlayerMiscrit] = []
    for i in range(4):
        if i < Server.Player.team.size():
            var id = Server.Player.team[i]
            var miscrit: PlayerMiscrit = Server.Player.miscrits[id]
            team.append(miscrit)

    spawn_misc_miscrits(misc_miscrits)
    spawn_team_miscrits(team)
    if spawn_trophies:
        spawn_trophies(Server.Player.boss_achievements)

func spawn_misc_miscrits(misc_miscrits: Array[PlayerMiscrit]):
    var misc_node = get_node("house_points/misc")
    var miscrits_node = get_node("miscrits")
    misc_miscrits.shuffle()
    for marker_id in self.get_node("house_points/misc").get_child_count():
        if marker_id >= misc_miscrits.size():
            return

        var miscrit = misc_miscrits[marker_id]
        var miscrit_node = (
            load("res://scenes/world/base_objects/base_house_miscrit.tscn").instantiate()
        )

        miscrit_node.position = misc_node.get_child(marker_id).position
        miscrits_node.add_child(miscrit_node)
        miscrit_node.setup(miscrit)
        await get_tree().process_frame


func spawn_team_miscrits(team: Array[PlayerMiscrit]):
    var team_node = get_node("house_points/team")
    var miscrits_node = get_node("miscrits")
    var team_node_children_count: int = team_node.get_child_count()
    for i in range(4):
        if i >= team_node_children_count:
            break
        if i < team.size():
            var miscrit_node = (
                load("res://scenes/world/base_objects/base_house_miscrit.tscn").instantiate()
            )

            miscrit_node.position = team_node.get_child(i).position
            miscrits_node.add_child(miscrit_node)
            miscrit_node.setup(team[i])
            await get_tree().process_frame

func spawn_trophies(boss_achievements: Dictionary) -> void :
    var trophy_table = get_node("objects/not_searchable/interiors/trophy_table")
    for element in ["fire", "water", "nature", "wind", "earth", "lightning"]:
        if boss_achievements.get(element + "_elementum", false):
            trophy_table.get_node(element).visible = true

func _exit_tree() -> void :
    WorldManager.exit_world.emit()
