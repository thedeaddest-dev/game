extends Node

var main_ui: MainUi = null

var current_dialogue = null

var tooltip: CommonTooltip = null
var battle_scene

var blocker_canvas: CanvasLayer


func _ready() -> void :
    blocker_canvas = CanvasLayer.new()
    blocker_canvas.layer = 5
    blocker_canvas.name = "blocker_canvas"
    get_tree().get_root().add_child.call_deferred(blocker_canvas)

func spawn_tooltip(text: String):
    if is_instance_valid(tooltip):
        tooltip.queue_free()
    var new: CommonTooltip = (
        load("res://scenes/common_ui/tooltips/common_tooltip.tscn").instantiate()
    )
    if is_instance_valid(battle_scene):
        battle_scene.add_child(new)
    else:
        Ui.add_child(new)
    new.screensize = get_viewport().get_visible_rect().size
    new.spawn(text)
    tooltip = new


func delete_tooltip():
    if is_instance_valid(tooltip):
        tooltip.exit()


func add_error(text):
    var node = load("res://scenes/popup/error.tscn").instantiate()
    add_node_to_ui(node)
    node.message(text)
    return node


func main_ui_play(animation):
    Ui.play(animation)


func add_node_to_ui(node_scene: Variant):
    UiManager.delete_tooltip()
    WorldManager.world_mouse_exit()
    WorldManager.acquire_move_lock()
    WorldManager.world_mouse_exit()
    var node
    if node_scene is PackedScene:
        node = node_scene.instantiate()
    else:
        node = node_scene

    if node.get("_on_exit_pressed") != null:
        Loader.loading_started.connect(node._on_exit_pressed)
    node.tree_exited.connect(move_blocking_node_exit_tree)
    if is_instance_valid(battle_scene):
        battle_scene.get_node("Control").add_child(node)
    elif get_tree().current_scene.name in ["login", "loader"]:
        get_tree().current_scene.add_child(node)
    else:
        Ui.add_child(node)


func move_blocking_node_exit_tree():
    WorldManager.release_move_lock()


const extra_position = {}


func center_node(node):
    var parent_size = node.get_parent().size
    node.position = parent_size / 2
    node.position.x -= node.size.x / 2
    node.position.y -= node.size.y / 2
    if extra_position.has(node.name):
        var position = extra_position[node.name]
        node.position += position


func black_anim(node, type: String):
    var fade_node = find_fade_node(node)
    if not fade_node:
        return
    var tween = create_tween()
    if type == "appear":
        fade_node.self_modulate.a = 0
        tween.tween_property(fade_node, "self_modulate:a", 0.5, 0.2).set_trans(Tween.TRANS_QUAD)
    else:
        tween.tween_property(fade_node, "self_modulate:a", 0, 0.2).set_trans(Tween.TRANS_QUAD)

func find_fade_node(node):
    if node.get_parent() is ColorRect:
        return node.get_parent()
    if node is ColorRect:
        return node
    if node.get_parent().has_node("exit"):
        return node.get_parent().get_node("exit")

    return null

func animate_ui_scene_appear(node):
    center_node(node)
    black_anim(node, "appear")
    var tween = create_tween()
    var position_ = node.position
    node.visible = true
    node.position.x = position_.x - 400
    tween.tween_property(node, "position:x", position_.x, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
    node.modulate = Color(1, 1, 1, 0)
    tween.parallel().tween_property(node, "modulate", Color(1, 1, 1, 1), 0.28).set_trans(Tween.TRANS_QUAD)
    tween.play()
    await tween.finished


func animate_ui_scene_disappear(node):
    black_anim(node, "remove")
    var tween = create_tween()
    var position_ = node.position
    tween.tween_property(node, "position:y", position_.y + 300, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(node, "modulate", Color(1, 1, 1, 0), 0.28).set_trans(
        Tween.TRANS_QUAD
    ).set_delay(0.13)
    tween.play()
    await tween.finished
    if is_instance_valid(node):
        node.visible = false
    if is_instance_valid(node):
        node.get_parent().visible = false


func add_dialogue(display_name: String, npc_name: String, npc_node):
    if !is_instance_valid(current_dialogue):
        if !WorldManager.move_locked():
            WorldManager.acquire_move_lock()
            WorldManager.world_mouse_exit()
            var node = load("res://scenes/npc_dialogue/npc_dialogue.tscn").instantiate()
            Ui.add_child(node)
            node.spawn(display_name, npc_name, npc_node)
            current_dialogue = node


func delete_dialogue():
    if is_instance_valid(current_dialogue):
        WorldManager.release_move_lock()
        current_dialogue.queue_free()
        current_dialogue = null


var lock_reasons: Array[String] = []

func block_all_inputs(reason: String):
    var node = cursor_set(Control.CURSOR_ARROW)
    await get_tree().process_frame
    get_tree().get_root().set_disable_input(true)
    lock_reasons.append(reason)
    Input.set_default_cursor_shape(Input.CURSOR_WAIT)
    await get_tree().process_frame
    node.queue_free()

func cursor_set(type):
    var root = get_tree().get_root()
    root.move_child(root.get_node("blocker_canvas"), root.get_child_count())
    var node = load("res://scenes/capture_input.tscn").instantiate()
    node.mouse_default_cursor_shape = type
    blocker_canvas.add_child(node)
    Input.set_default_cursor_shape(Input.CURSOR_WAIT)
    return node


func release_inputs_block(_reason: String):
    release_all_inputs_block()

func release_all_inputs_block():
    lock_reasons = []
    get_tree().get_root().set_disable_input(false)
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func ui_blocked():
    return !lock_reasons.is_empty()

func spawn_battle(match_id: String, spectate: bool = false):
    Server.current_battle_id = match_id
    Server.spectator = spectate
    Loader.add_scene_to_load("res://scenes/battle/battle.tscn")

func show_store(type: String):
    if OS.has_feature("mobile"):
        if OS.has_feature("android"):
            if !Google.connected:
                Main.show_popup("Google Play Billing not connected")
            else:
                popup_store(type)
        elif OS.has_feature("ios"):
            if !Apple.initialized:
                Main.show_popup("Not running under Apple environment")
            elif !Server.Player.apple:
                Main.show_popup("Link your Apple ID in settings in order to use the store")
            else:
                popup_store(type)
    else:
        if !SteamEngine.initialized:
            Main.show_popup("Please use the Steam launcher to access the store")
        elif !Server.Player.steam:
            Main.show_popup("Link your Steam ID in settings in order to use the store")
        else:
            popup_store(type)

func popup_store(store: String):
    var store_scene: Store = load("res://scenes/store/store.tscn").instantiate()
    add_node_to_ui(store_scene)
    store_scene.setup(store)
