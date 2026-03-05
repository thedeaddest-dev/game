extends PopupMain
class_name Breed

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var active_team: HBoxContainer = %TeamCrits
@onready var inactive_team: GridContainer = %InactiveCrits
@onready var drag_misc: TextureRect = %DragMisc
@onready var team_drag: HBoxContainer = %TeamDrag
@onready var possible_rating: Label = %possible_rating
@onready var possible_miscrits: HBoxContainer = %possible_miscrits
@onready var rating_label: Label = %rating_label
@onready var filters_animation_player: AnimationPlayer = %FiltersAnimationPlayer

var all_ids = []
var selected: Array[int] = []
var position_save = Vector2()
var picked_node = null
var released_nodes = []

var node_entered
var rarity_idx = 0
var filter = "All"
var page: int = 0
var max_pages: int:
    set(value):
        max_pages = value
        set_changer_opacity()


func set_changer_opacity():
    %left.modulate.a = 1.0 if page > 0 else 0.3
    %left.disabled = page == 0
    %right.modulate.a = 1.0 if page < max_pages - 1 else 0.3
    %right.disabled = page == max_pages - 1


func _ready() -> void :
    await get_tree().process_frame
    Server.Player.sort_miscrits()
    all_ids = Server.Player.filter_miscrits(1)
    %no_miscrits.visible = all_ids.size() == 0

    for node in active_team.get_children():
        var container_node = node.get_node("team_container")
        container_node.button_down.connect(node_button_down.bind(container_node, "Team"))
        container_node.button_up.connect(node_button_up.bind(container_node, "Team"))

    for id in 12:
        var node = inactive_team.get_child(id)
        node.button_down.connect(node_button_down.bind(node, "Misc"))
        node.button_up.connect(node_button_up.bind(node, "Misc"))

    for node in active_team.get_children():
        var dragnode = team_drag.get_node(str(node.get_index()))
        dragnode.get_node("DragHere").mouse_entered.connect(TeamMouseEntered.bind(node))
        dragnode.get_node("DragHere").mouse_exited.connect(TeamMouseExited.bind(node))

    max_pages = ceili((all_ids.size() - 4) / 12.0)
    setup_changers()
    update_team()
    update_inactive()

    Server.Player.changed.connect(update_state)
    %filters.on_filter.connect(_on_filter_update)

    super._ready()

func _on_filter_update(skip: bool = false):
    if !skip:
        page = 0
    update_inactive()
    %filter_button.set_count( %filters.get_filter_count())

func update_state(type: String, _value: Variant):
    if type in ["team", "miscrits"]:
        all_ids = Server.Player.filter_miscrits(1)
        for id in selected:
            if id not in all_ids:
                selected.erase(id)
        update_team()

func get_min_max_rating():
    var max_sum = 0
    for stat in Constants.stat_keys:
        var values = []
        for id in selected:
            var miscrit = Server.Player.miscrits[id]
            values.append(miscrit.get(stat))
        values.sort()
        max_sum += values[-1]
    var max_rating = Constants.ratings[18 - max_sum]
    return max_rating


func set_possible_avatars():
    for node in possible_miscrits.get_children():
        node.queue_free()

    var unique_ids = []
    for id in selected:
        var miscrit = Server.Player.miscrits[id]
        if unique_ids.has(miscrit.mId):
            continue
        unique_ids.append(miscrit.mId)
        var avatar: MiscritButton = load("res://scenes/common_ui/buttons/miscrit_button.tscn").instantiate()
        avatar.mouse_default_cursor_shape = Control.CURSOR_ARROW
        possible_miscrits.add_child(avatar)
        avatar.setup(miscrit.metadata)


func update_possible_results():
    possible_miscrits.visible = selected.size() == 3
    possible_rating.visible = selected.size() == 3
    rating_label.visible = selected.size() == 3

    if selected.size() != 3:
        return

    set_possible_avatars()
    var rating = get_min_max_rating()
    var color = Utils.get_rating_color(rating)
    possible_rating.text = tr("UBREED_RATING_OR_BELOW") % rating
    possible_rating.add_theme_color_override("font_color", color)
    possible_rating.add_theme_color_override("font_outline_color", color.darkened(0.7))


func setup_changers():
    for node in [ %left, %right]:
        node.pressed.connect(_on_changer_clicked.bind(node.name))


func _on_changer_clicked(direction: String):
    if direction == "right" and page < max_pages - 1:
        page += 1
        update_inactive()
    elif direction == "left" and page != 0:
        page -= 1
        update_inactive()

func update_team():
    for i in range(3):
        var party_miscrit: PartyMiscrit = active_team.get_child(i)
        if i > selected.size() - 1:
            party_miscrit.update(null, i + 1)
        else:
            var id = selected[i]
            var miscrit = Server.Player.miscrits[id]
            party_miscrit.update(miscrit, i + 1)

func filtered_inactive():
    var ids = %filters.get_filtered_miscrits(selected)
    max_pages = ceili(ids.size() / 12.0)
    return ids.slice(12 * page, 12 * page + 12)


func update_inactive():
    for node in inactive_team.get_children():
        node.visible = false

    var id = 0
    var filtered = filtered_inactive()
    for miscrit in filtered:
        if id == 12:
            break
        var node: TeamContainer = inactive_team.get_child(id)
        node.visible = true
        node.update(Server.Player.miscrits[miscrit])
        id += 1

    while id < 12:
        inactive_team.get_child(id + 12).visible = true
        id += 1


func node_button_up(node: TeamContainer, _from: String):
    var changed = false
    if is_instance_valid(node_entered):
        if node_entered.name == "DragMisc":
            selected.erase(node.miscrit.id)
            changed = true
        else:
            if !picked_node.miscrit.id in selected:
                if selected.size() <= node_entered.get_index() and selected.size() <= 2:
                    selected.append(picked_node.miscrit.id)
                    changed = true
                else:
                    selected[node_entered.get_index()] = picked_node.miscrit.id
                    changed = true
            else:
                if node_entered.get_node("team_container").visible:
                    if node_entered.get_node("team_container").miscrit.id != picked_node.miscrit.id:
                        var TeamCopy = selected.duplicate(false)
                        selected[TeamCopy.find(picked_node.miscrit.id)] = (
                            node_entered.get_node("team_container").miscrit.id
                        )
                        selected[TeamCopy.find(node_entered.get_node("team_container").miscrit.id)] = (
                            picked_node.miscrit.id
                        )

                        changed = true
                else:
                    if selected[-1] != picked_node.miscrit.id:
                        selected.erase(picked_node.miscrit.id)
                        selected.append(picked_node.miscrit.id)
                        changed = true

    if changed:
        node.position = position_save
        node.z_index = 0
        update_inactive()
        update_team()
        update_possible_results()
    else:
        released_nodes.append([picked_node, position_save])

    picked_node = null
    animation_player.stop()

    if drag_misc.visible:
        animation_player.play_backwards("DragMisc")
        await animation_player.animation_finished
        drag_misc.visible = false
    if (
        get_node("popup/popup/TeamDrag/2/DragHere").visible
        and get_node("popup/popup/TeamDrag/2/DragHere").self_modulate != Color(0, 0, 0, 0)
    ):
        animation_player.play_backwards("DragHere")
        await animation_player.animation_finished
    for Reset in team_drag.get_children():
        Reset.get_node("DragHere").visible = false


func node_button_down(node, from):
    for check_empty in team_drag.get_children():
        if active_team.get_child(check_empty.get_index()).get_node("%team_container").visible:
            check_empty.get_node("DragHere/Label").text = tr("GDRAG_REPLACE")
        else:
            check_empty.get_node("DragHere/Label").text = tr("GDRAG_ADD")
    position_save = node.position
    picked_node = node
    node.z_index = 2
    if from == "Misc":
        animation_player.play("DragHere")
    else:
        animation_player.play("DragMisc")
        drag_misc.visible = true
        for Reset in team_drag.get_children():
            Reset.get_node("DragHere").visible = true
            Reset.get_node("DragHere").self_modulate = Color(0, 0, 0, 0)


func _process(_delta):
    if is_instance_valid(picked_node):
        var pos = picked_node.get_parent().get_local_mouse_position()
        pos.x -= 81.5
        pos.y -= 31.5
        picked_node.position = picked_node.position.lerp(pos, get_process_delta_time() * 10)
        update_texture_position(picked_node)

    for n in released_nodes:
        if is_instance_valid(n[0]):
            n[0].position = n[0].position.lerp(n[1], get_process_delta_time() * 22)
            n[0].disabled = true
            update_texture_position(n[0])
            if is_position_close(n[0].position, n[1]):
                finalize_node_position(n[0], n[1])
                released_nodes.erase(n)
        else:
            released_nodes.erase(n)


func update_texture_position(node):
    if node.get_parent().has_node("image"):
        var texture = node.get_parent().get_node("image")
        texture.position = node.position
        texture.position.y -= 118.5
        texture.position.x += 14
        texture.z_index = 1


func is_position_close(pos1, pos2, threshold = 1):
    return abs(pos1.x - pos2.x) < threshold and abs(pos1.y - pos2.y) < threshold


func finalize_node_position(node, target_pos):
    node.position = target_pos
    node.z_index = 0
    node.disabled = false
    if node.get_parent().has_node("image"):
        var texture = node.get_parent().get_node("image")
        texture.position = target_pos
        texture.z_index = 0
        texture.position.y -= 120
        texture.position.x += 14


func _on_drag_misc_mouse_entered():
    node_entered = drag_misc


func _on_drag_misc_mouse_exited():
    node_entered = null


func TeamMouseEntered(node):
    node_entered = node


func TeamMouseExited(_node):
    node_entered = null


func _on_breed():
    var cost = 1500 if Server.Player.right_traits.has(400) else 3000
    if selected.size() != 3:
        return Main.show_popup(tr("UBREED_PLEASE_DRAG_3_MISCRITS"), tr("GNOTICE"))
    for id in selected:
        if Server.Player.team.has(id):
            return Main.show_popup(tr("UBREED_ERROR_CANT_BREED_MISCRITS_IN_TEAM"))
        else:
            var miscrit = Server.Player.miscrits[id]
            if miscrit.fav:
                return Main.show_popup("%s is marked as a favorite! Unfavorite it to breed." % miscrit.get_name())
    await Main.show_popup(
            tr("UBREED_CONFIRMATION_MESSAGE") % cost, 
            tr("GCONFIRMATION"), 
            tr("GYES"), 
            true, 
            tr("GCANCEL"), 
            _on_breed_confirm, 
            func(): return
        )


func _on_breed_confirm():
    var cost = 1500 if Server.Player.right_traits.has(400) else 3000
    if Server.Player.gold < cost:
        return Main.show_popup(tr("UBREED_ERROR_NOT_ENOUGH_GOLD"))
    %breed.toggle_loading()
    UiManager.block_all_inputs("breed")
    var res_json = await Server.rpc_call("breed", {"miscrits": selected}, true)
    if not res_json["success"]:
        Main.show_popup(tr("UBREED_ERROR_UNSUCESSFULL"))
        %breed.toggle_loading()
    else:
        var new_miscrit = Server.Player.insert_miscrit(res_json["data"])
        Server.Player.remove_miscrits(selected)
        Server.Player.set_prop("gold", Server.Player.gold - cost)
        Main.show_miscrit(new_miscrit, "breed")
        _on_exit_pressed()
    UiManager.release_inputs_block("breed")


func _on_exit_pressed() -> void :
    _on_close()


func _on_close():
    super._on_exit_pressed()


func _on_filter_button_on_toggle(on: bool) -> void :
    filters_animation_player.play("spawn" if on else "exit")
