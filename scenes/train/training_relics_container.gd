extends TextureRect
class_name TrainingRelics

@onready var alt: bool = false
@onready var relics: VBoxContainer = $relics
@onready var more_relic: TextureRect = %MoreRelic

signal on_equip

var miscrit: PlayerMiscrit
var slot_id: int
const levels = [[5, 10], [15, 20], [25, 30], [35]]

var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()
        display()

var max_pages: int = 0
var curr_relics = []


func _ready():
    for node in [ %up, %down]:
        node.pressed.connect(_on_page_change.bind(node.name))

    for i in range(4):
        var relic = relics.get_child(i)
        relic.pressed.connect(_on_relic_pressed.bind(i))
        relic.mouse_entered.connect(_on_relic_mouse_entered.bind(relic))
        relic.mouse_exited.connect(_on_relic_mouse_exited.bind(relic))


func setup(idx: int, _miscrit: PlayerMiscrit):
    page = 0
    miscrit = _miscrit
    slot_id = idx
    alt = false
    %loading.visible = true
    await Server.Player.load_inventory()
    %loading.visible = false
    curr_relics = Server.Player.relics.filter( func(relic): return levels[idx].has(relic.level))
    max_pages = ceili(curr_relics.size() / 4.0)
    set_changer_opacity()
    display()


func _on_page_change(direction: String):
    if direction == "up" and page > 0:
        page -= 1
    elif direction == "down" and page < max_pages - 1:
        page += 1


func set_changer_opacity():
    if page == 0:
        %up.disable()
    else:
        %up.enable()
    if page == max_pages - 1:
        %down.disable()
    else:
        %down.enable()


func display():
    if %loading.visible:
        return
    var curr = curr_relics.slice(page * 4, (page + 1) * 4)
    for i in range(4):
        if i >= curr.size():
            relics.get_child(i).visible = false
        else:
            relics.get_child(i).visible = true
            relics.get_child(i).setup(curr[i])

    more_relic.visible = curr.size() < 4


func _on_relic_pressed(idx: int):
    var message = "UTRAIN_RELICS_EQUIP_EMPTY"
    if alt:
        if not miscrit.relics[slot_id]:
            Main.show_popup("Please equip a primary relic before adding a secondary relic")
            return
        message = "Are you sure you want to equip a secondary relic?\nSet it as the active relic to gain its stats in battle"
    var equipped = miscrit.alt_relics[slot_id] if alt else miscrit.relics[slot_id]
    if equipped:
        message = "UTRAIN_RELICS_EQUIP_REPLACE"
    await Main.show_popup(tr(message), tr("UTRAIN_RELICS_EQUIP_RELIC"), tr("UTRAIN_RELICS_EQUIP"), true, null, func(): equip_relic(idx))


func equip_relic(idx: int):
    var relic = curr_relics[page * 4 + idx]
    var equipped = miscrit.alt_relics[slot_id] if alt else miscrit.relics[slot_id]

    var other = miscrit.relics[slot_id] if alt else miscrit.alt_relics[slot_id]
    if other and other.id == relic.id:
        await Main.show_popup("This relic is already equipped in the other slot")
        return

    UiManager.block_all_inputs("relic")
    var destroy = true if equipped else false
    var res = await Server.rpc_call("equip_relic", {"relicId": relic.id, "miscritId": miscrit.id, "destroy": destroy, "alt": alt}, true)
    if not res["success"]:
        await Main.show_popup(tr("UTRAIN_RELICS_EQUIP_ERROR"))
    else:
        SoundManager.play_once("ui/train_relic_equip")
        Server.Player.update_inventory("relics", relic, -1)
        miscrit.equip_relic(slot_id, relic, alt)
        on_equip.emit()
    UiManager.release_inputs_block("relic")


func _on_relic_mouse_entered(node: InventoryRelic) -> void :
    UiManager.spawn_tooltip(tr("UTRAIN_RELICS_CLICK_TO_EQUIP") % ctr.get_relic_name(node.relic.name))
    node.modulate = Color(1.15, 1.15, 1.15)


func _on_relic_mouse_exited(node: InventoryRelic) -> void :
    UiManager.delete_tooltip()
    node.modulate = Color(1, 1, 1)


func _on_more_relic_mouse_entered() -> void :
    more_relic.modulate = Color(1.2, 1.2, 1.2)


func _on_more_relic_mouse_exited() -> void :
    more_relic.modulate = Color(1, 1, 1)
