extends TextureButton
class_name RelicSlot

@onready var relic_image: TextureRect = %relic

@export var special: bool = false
@export var locked: bool = false
@export var training: bool = false
@export var battle: bool = false
@export var selected: bool = false

var empty_bg = preload("res://assets/scenes/common/RelicSlotEmpty.png")
var equipped_bg = preload("res://assets/scenes/common/RelicSlotEquipped.png")
var locked_bg = preload("res://assets/scenes/common/RelicSlotLocked.png")
var unlocked_bg = preload("res://assets/scenes/common/RelicSlotUnlocked.png")
var special_bg = preload("res://assets/scenes/shop/ShopSpecialRelicSlot.png")

var equipped: bool = false
var relic: Relic


func setup(_locked: bool, _relic: Variant = null):
    locked = _locked
    if locked:
        equipped = false
        if training or battle:
            mouse_default_cursor_shape = Control.CURSOR_ARROW
            if mouse_entered.is_connected(_on_mouse_entered):
                mouse_entered.disconnect(_on_mouse_entered)
                mouse_exited.disconnect(_on_mouse_exited)
        texture_normal = locked_bg
        relic_image.visible = false
    elif not locked:
        if training or battle:
            if training:
                mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
            if !mouse_entered.is_connected(_on_mouse_entered):
                mouse_entered.connect(_on_mouse_entered)
                mouse_exited.connect(_on_mouse_exited)
        if _relic:
            relic = _relic
            relic_image.visible = true
            relic_image.texture = null
            equipped = true
            if not training and not battle:
                texture_normal = special_bg if (_relic.special and special) else equipped_bg
            else:
                texture_normal = equipped_bg
            HttpService.load_relic(relic_image, "texture", _relic.name)
            if battle:
                relic_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
                relic_image.stretch_mode = TextureRect.STRETCH_SCALE
                relic_image.position = Vector2(7, 7)
                relic_image.size = Vector2(41, 41)
        else:
            relic_image.visible = false
            relic_image.texture = null
            equipped = false
            texture_normal = empty_bg

    relic_image.set_anchors_preset(Control.PRESET_CENTER)
    queue_redraw()

func toggle(selected: bool):
    disabled = !selected
    modulate.a = 1.2 if selected else 0.5
    mouse_default_cursor_shape = Control.CURSOR_ARROW if !selected else Control.CURSOR_POINTING_HAND


func release():
    selected = false
    %selected.visible = false
    disabled = false
    modulate = Color(1, 1, 1, 1)
    mouse_default_cursor_shape = (
        Control.CURSOR_POINTING_HAND if not locked else Control.CURSOR_ARROW
    )


func _on_mouse_entered():
    if equipped and !disabled:
        UiManager.spawn_tooltip("%s\n\n%s" % [ctr.get_relic_name(relic.name), relic.effects])
    if training and !equipped and !disabled:
        UiManager.spawn_tooltip(tr("UTRAIN_CLICK_TO_EQUIP"))
    if not disabled:
        modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited():
    UiManager.delete_tooltip()
    if not disabled:
        modulate = Color(1, 1, 1)

func toggle_select(_selected: bool, animate_scale: bool = true):
    selected = _selected
    %selected.visible = _selected
    if selected:
        var tween: Tween = create_tween()
        if animate_scale:
            %selected.scale = Vector2(0.785, 0.785)
            tween.tween_property( %selected, "scale", Vector2(0.645, 0.645), 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
        else:
            %selected.scale = Vector2(0.645, 0.645)
        %selected.self_modulate.a = 0.0
        tween.parallel().tween_property( %selected, "self_modulate:a", 1.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
