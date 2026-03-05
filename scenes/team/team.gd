extends PopupMain
class_name Team

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var active_team: HBoxContainer = %TeamCrits
@onready var inactive_team: GridContainer = %InactiveCrits
@onready var drag_misc: TextureRect = %DragMisc
@onready var team_drag: HBoxContainer = %TeamDrag
@onready var filters_animation_player: AnimationPlayer = %FiltersAnimationPlayer

@onready var my_team = Server.Player.team.duplicate()

var position_save = Vector2()
var picked_node = null
var released_nodes = []
var curr: Array[int] = []

var node_entered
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

    setup_changers()
    update_team()
    update_inactive()

    Server.Player.changed.connect(update_state)
    %filters.on_filter.connect(_on_filter_update)

    super._ready()

    if Settings.settings.get("filters", false):
        %filter_button.button_pressed = true

func _on_filter_update(skip: bool = false):
    if !skip:
        page = 0
    update_inactive()
    %filter_button.set_count( %filters.get_filter_count())

func update_state(type: String, _value: Variant):
    if type in ["team", "miscrits"]:
        my_team = Server.Player.team.duplicate()
        update_team()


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
    for i in range(4):
        var party_miscrit: PartyMiscrit = active_team.get_child(i)
        if i > my_team.size() - 1:
            party_miscrit.update(null, i + 1)
        else:
            var id = my_team[i]
            var miscrit = Server.Player.miscrits[id]
            party_miscrit.update(miscrit, i + 1)


func filtered_inactive():
    var ids = %filters.get_filtered_miscrits(my_team)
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
            my_team.erase(node.miscrit.id)
            changed = true
        else:
            if !picked_node.miscrit.id in my_team:
                if my_team.size() <= node_entered.get_index() and my_team.size() <= 3:
                    my_team.append(picked_node.miscrit.id)
                    changed = true
                else:
                    my_team[node_entered.get_index()] = picked_node.miscrit.id
                    changed = true
            else:
                if node_entered.get_node("team_container").visible:
                    if node_entered.get_node("team_container").miscrit.id != picked_node.miscrit.id:
                        var TeamCopy = my_team.duplicate(false)
                        my_team[TeamCopy.find(picked_node.miscrit.id)] = node_entered.get_node("team_container").miscrit.id
                        my_team[TeamCopy.find(node_entered.get_node("team_container").miscrit.id)] = picked_node.miscrit.id

                        changed = true
                else:
                    if my_team[-1] != picked_node.miscrit.id:
                        my_team.erase(picked_node.miscrit.id)
                        my_team.append(picked_node.miscrit.id)
                        changed = true

    if changed:
        node.position = position_save
        node.z_index = 0
        update_inactive()
        update_team()
    else:
        released_nodes.append([picked_node, position_save])

    picked_node = null
    animation_player.stop()

    if drag_misc.visible:
        animation_player.play_backwards("DragMisc")
        await animation_player.animation_finished
        drag_misc.visible = false
    if (
        get_node("popup/popup/TeamDrag/3/DragHere").visible
        and get_node("popup/popup/TeamDrag/3/DragHere").self_modulate != Color(0, 0, 0, 0)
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


func _on_save():
    if my_team == Server.Player.team:
        _on_exit_pressed()
        return
    if my_team.size() == 0:
        return Main.show_popup(tr("UMAINUI_TEAM_NEED_ATLEAST_ONE_MISCRIT"))
    %save.toggle_loading()
    UiManager.block_all_inputs("team")
    var res_json = await Server.rpc_call("update_team", {"team": my_team}, true)
    if not res_json["success"]:
        Main.show_popup(tr("UMAINUI_TEAM_FAILED_TO_SAVE"))
        %save.toggle_loading()
    else:
        Server.Player.set_prop("team", my_team.duplicate())
        _on_exit_pressed()
    UiManager.release_inputs_block("team")


func _on_exit_pressed() -> void :
    if my_team != Server.Player.team:
        await Main.show_popup(
                tr("UMAINUI_TEAM_EXIT_WITH_CHANGES"), 
                tr("UMAINUI_TEAM_SAVE_CHANGES"), 
                tr("GYES"), 
                false, 
                tr("GNO"), 
                _on_save, 
                _on_close, 
            )
    else:
        _on_close()


func _on_close():
    super._on_exit_pressed()


func _on_teams_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/team/teams.tscn").instantiate())


func _on_filter_button_on_toggle(on: bool) -> void :
    Settings.toggle_filters(on)
    filters_animation_player.play("spawn" if on else "exit")


func _on_manage_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/manage/manage.tscn").instantiate())
