extends TextureButton
class_name BenchedMiscritAvatar

@export var show_rating: bool = false
@export var large: bool = false

var miscrit: BattleMiscrit
var locked: bool = false

func _ready():
    modulate = Color(1.0, 1.0, 1.0)

func setup(_miscrit: BattleMiscrit, reverse: bool = false):
    miscrit = _miscrit
    var evo_id = miscrit.get_evo()

    texture_normal = null
    HttpService.load_miscrit( %avatar, "texture_normal", miscrit.metadata, evo_id, "avatars", false)

    %element_icon.element = miscrit.metadata.element
    %element_icon.update()

    if miscrit.metadata.rarity:
        %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.metadata.rarity)
    else:
        %rarity.texture = null

    if miscrit.chp == 0:
        var _material = ShaderMaterial.new()
        _material.shader = preload("res://shaders/grayscale.gdshader")
        %slash.visible = true
        lock()
        material = _material
    else:
        disabled = false
        %slash.visible = false
        modulate = Color(1.0, 1.0, 1.0)
        material = null

    %rating.visible = show_rating
    if show_rating:
        %rating.setup(miscrit)

    if reverse:
        %element_icon.position.x = 43


func _on_pressed() -> void :
    if locked:
        return

    await Main.show_popup(
        tr("GBATTLE_ARE_YOU_SURE_YOU_WANT_TO_SWITCH"), 
        tr("GBATTLE_SWITCH"), 
        tr("GYES"), 
        true, 
        tr("GNO"), 
        func(): do_switch(), 
        func(): return
    )

func do_switch():
    Server.emit_signal("on_switch_miscrit")
    await Server.send_battle_state(BattleEnum.Opcode.SWITCH, {"id": miscrit.id})

func lock():
    locked = true
    disabled = true

func unlock():
    locked = false
    if miscrit.chp <= 0:
        return
    disabled = false

func _on_mouse_entered() -> void :
    if locked:
        return

    if miscrit.chp <= 0:
        UiManager.spawn_tooltip(tr("GBATTLE_YOU_CANT_SWITCH_TO_A_FALLEN_MISCRIT"))

    if not disabled:
        UiManager.spawn_tooltip(tr("GBATTLE_CLICK_TO_SWITCH_TO") % miscrit.name)
        %swap.visible = true
        modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    %swap.visible = false
    UiManager.delete_tooltip()

    if not disabled:
        modulate = Color(1, 1, 1)
