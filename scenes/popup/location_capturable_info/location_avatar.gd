extends ColorRect
class_name LocationAvatar

var miscrit: Miscrit
var seen: bool

var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)

func setup(_miscrit: Miscrit):
    miscrit = _miscrit

    empty()
    seen = miscrit.captured_evos[0]
    %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.rarity)
    HttpService.load_miscrit( %avatar, "texture_normal", miscrit, 0, "avatars", false)

    if not seen:
        mouse_default_cursor_shape = Control.CURSOR_ARROW
        %avatar.mouse_default_cursor_shape = Control.CURSOR_ARROW
        var _material = ShaderMaterial.new()
        _material.shader = preload("res://shaders/grayscale.gdshader")
        %avatar.material = _material

func empty():
    %avatar.texture_normal = load("res://assets/scenes/miscripedia/MiscritUnknown.png")

func _ready():
    modulate = normal_modulate
    %avatar.connect("mouse_entered", _on_mouse_entered)
    %avatar.connect("mouse_exited", _on_mouse_exited)
    %avatar.connect("pressed", _on_pressed)


func _on_pressed():
    if not seen:
        return
    var miscripedia: Miscripedia = load("res://scenes/miscripedia/miscripedia.tscn").instantiate()
    UiManager.add_node_to_ui(miscripedia)
    miscripedia._on_evo_click(miscrit, 0, true)

func _on_mouse_entered():
    if seen:
        UiManager.spawn_tooltip(tr("GCLICK_FOR_DETAILS") % miscrit.get_display_name(0))
        modulate = hover_modulate
    else:
        UiManager.spawn_tooltip(tr("GNOT_CAPTURED_YET") % miscrit.get_display_name(0))


func _on_mouse_exited():
    UiManager.delete_tooltip()
    modulate = normal_modulate
