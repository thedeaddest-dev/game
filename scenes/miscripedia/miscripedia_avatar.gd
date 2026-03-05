extends TextureButton
class_name MiscripediaAvatar

@export var border_color = Color("#693d24")
@export var bypass: bool = false
@export var border_width = 3
@export var checklist: bool = false

var miscrit: Miscrit
var evo_id: int
var seen: bool

var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)
var image_loader: Node

signal evo_clicked


func setup(_miscrit: Miscrit, _evo_id: int, _disabled: bool = false):
    miscrit = _miscrit
    evo_id = _evo_id

    HttpService.cancel_request_for_node(self, "texture_normal")
    texture_normal = load("res://assets/scenes/miscripedia/MiscritUnknown%s.png" % (evo_id + 1))

    if _disabled:
        normal_modulate = Color(1, 1, 1, 0.5)
        modulate = Color(1, 1, 1, 0.5)
    else:
        modulate = Color(1, 1, 1)
        normal_modulate = Color(1, 1, 1)

    seen = miscrit.seen_evos[evo_id]
    %rarity.visible = seen or bypass
    if seen or bypass:
        %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.rarity)
        HttpService.load_miscrit(self, "texture_normal", miscrit, evo_id, "avatars", false)
    else:
        texture_normal = load("res://assets/scenes/miscripedia/MiscritUnknown%s.png" % (evo_id + 1))

    if checklist:
        %check.visible = miscrit.captured_evos[evo_id]

func empty():
    texture_normal = load("res://assets/scenes/miscripedia/MiscritUnknown.png")

func _ready():
    modulate = normal_modulate
    connect("mouse_entered", _on_mouse_entered)
    connect("mouse_exited", _on_mouse_exited)
    connect("pressed", _on_pressed)


func _on_pressed():
    if not seen:
        return
    evo_clicked.emit()


func _on_mouse_entered():
    if seen:
        UiManager.spawn_tooltip(tr("GCLICK_FOR_DETAILS") % miscrit.get_display_name(evo_id))
    modulate = hover_modulate


func _on_mouse_exited():
    UiManager.delete_tooltip()
    modulate = normal_modulate


func _draw():
    var rect = Rect2(Vector2.ZERO, size)
    draw_rect(rect, border_color, false, border_width)
