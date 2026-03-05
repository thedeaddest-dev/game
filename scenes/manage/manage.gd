extends PopupMain
class_name Manage

@onready var miscrits: GridContainer = %miscrits
@onready var filters_animation_player: AnimationPlayer = %FiltersAnimationPlayer


var selected: Array = []
var page: int = 0
var max_pages: int:
    set(value):
        max_pages = value
        set_changer_opacity()

func _ready():
    %selected.text = tr("UMANAGE_MISCRITS_X_SELECTED") % 0
    for node in [ %left, %right]:
        node.pressed.connect(_on_changer_clicked.bind(node.name))

    for node in miscrits.get_children():
        node.on_select.connect(_on_select)

    Server.Player.release_event.connect(_on_release)
    Server.Player.changed.connect(update_state)
    %filters.on_filter.connect(_on_filter_update)

    %deselect.disable()
    %favorite.disable()
    %release.disable()

    update_miscrits()
    super._ready()

func update_state(type: String, _value: Variant):
    if type in ["team", "miscrits"]:
        update_miscrits()

func set_changer_opacity():
    %left.modulate.a = 1.0 if page > 0 else 0.3
    %left.disabled = page == 0
    %right.modulate.a = 1.0 if page < max_pages - 1 else 0.3
    %right.disabled = page == max_pages - 1

func _on_changer_clicked(direction: String):
    if direction == "right" and page < max_pages - 1:
        page += 1
        update_miscrits()
    elif direction == "left" and page != 0:
        page -= 1
        update_miscrits()

func _on_release():
    selected = []
    page = 0
    Server.Player.set_prop("team", Server.Player.team)
    Server.Player.set_prop("miscrits", Server.Player.miscrits)
    update_miscrits()

func _on_filter_update(skip: bool = false):
    if !skip:
        page = 0
    update_miscrits()
    %filter_button.set_count( %filters.get_filter_count())

func filtered_miscrits():
    var ids = %filters.get_filtered_miscrits([])
    max_pages = ceili(ids.size() / 18.0)
    return ids.slice(18 * page, 18 * page + 18)

func update_miscrits():
    for node in miscrits.get_children():
        node.visible = false

    var id = 0
    var filtered = filtered_miscrits()
    for miscrit in filtered:
        if id == 18:
            break
        var node: ManageMiscrit = miscrits.get_child(id)
        node.visible = true
        node.setup(Server.Player.miscrits[miscrit], selected.has(miscrit))
        id += 1

func _on_select(id: int, on: bool):
    if on and not selected.has(id):
        selected.append(id)
    elif !on:
        selected.erase(id)

    %selected.text = tr("UMANAGE_MISCRITS_X_SELECTED") % selected.size()
    if !selected.size():
        %deselect.disable()
        %favorite.disable()
        %release.disable()
    else:
        %deselect.enable()
        %favorite.enable()
        %release.enable()


func _on_filter_button_on_toggle(on: bool) -> void :
    filters_animation_player.play("spawn" if on else "exit")


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_deselect_pressed() -> void :
    selected = []
    update_miscrits()


func _on_favorite_pressed() -> void :
    Main.show_popup(
        tr("UMANAGE_MISCRITS_FAVORITE_PRESSED_POPUP_TEXT") % selected.size(), 
        tr("UMANAGE_MISCRITS_FAVORITE_PRESSED_POPUP_HEADER"), tr("GYES"), true, tr("GNO"), 
        _on_favorite_confirm, func(): return
    )

func _on_favorite_confirm():
    UiManager.block_all_inputs("fav")
    %favorite.toggle_loading()
    var res = await Server.rpc_call("fav_miscrit", {"ids": selected, "fav": true}, true)
    if not res["success"]:
        Main.show_popup(tr("UMANAGE_MISCRITS_FAVORITING_ERROR"))
    else:
        for id in selected:
            Server.Player.miscrits[id].fav = true
        selected = []
        Server.Player.set_prop("miscrits", Server.Player.miscrits)
        Server.Player.set_prop("team", Server.Player.team)
        %favorite.disable()
    %favorite.toggle_loading()
    UiManager.release_all_inputs_block()

func _on_release_pressed() -> void :
    for id in selected:
        var miscrit = Server.Player.miscrits[id]
        if miscrit.fav:
            Main.show_popup(tr("UMANAGE_MISCRITS_TRYING_TO_RELEASE_FAVORITE_ERROR") % miscrit.get_name())
            return

    var scene: ReleaseAll = load("res://scenes/popup/release_all.tscn").instantiate()
    UiManager.add_node_to_ui(scene)
    scene.setup(selected)
