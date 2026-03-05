extends TextureRect
class_name MiscritAvatar

var border_color = Color("#22313F")
var border_width = 2

@export var border = false
@export var tooltip = false
@export var show_rating: bool = false
@export var large: bool = false

var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)
var miscrit: PlayerMiscrit
var tween: Tween

@onready var bg = preload("res://assets/scenes/common/MiscritAvatarBG.png")

func _ready():
    modulate = normal_modulate
    connect("mouse_entered", _on_mouse_entered)
    connect("mouse_exited", _on_mouse_exited)


func setup(_miscrit: PlayerMiscrit, _border: bool = false):
    miscrit = _miscrit
    var evo_id = miscrit.get_evo()
    %avatar.texture = null
    %level.visible = true
    %level_value.text = str(miscrit.level)
    HttpService.load_miscrit( %avatar, "texture", miscrit.metadata, evo_id, "avatars", false)
    if miscrit.metadata.rarity:
        %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.metadata.rarity)
    else:
        %rarity.texture = null

    if tween:
        tween.kill()
        tween = null

    if _border or border:
        %border.visible = true
        texture = null
    else:
        %border.visible = false
        texture = bg

    if miscrit.chp == 0:
        var _material = ShaderMaterial.new()
        _material.shader = preload("res://shaders/grayscale.gdshader")
        %avatar.material = _material
    else:
        modulate = normal_modulate
        %avatar.material = null

    if large:
        self.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        self.custom_minimum_size = Vector2(58, 62)
        self.size = Vector2(58, 62)
        %avatar.size = Vector2(50, 50)
        %avatar.position = Vector2(4, 4)
        %level.position = Vector2(48, 51)

    %rating.visible = show_rating
    if show_rating:
        %rating.setup(miscrit)

func empty():
    if tween:
        tween.kill()
        modulate = Color.WHITE
        tween = null
    %avatar.texture = null
    %rarity.texture = null
    %level.visible = false
    %rating.visible = false


func _on_mouse_entered(_world: Variant = null):
    modulate = hover_modulate
    if tooltip:
        UiManager.spawn_tooltip(miscrit.get_name())


func _on_mouse_exited(_world: Variant = null):
    modulate = normal_modulate
    if tooltip:
        UiManager.delete_tooltip()


func toggle_flash():
    if miscrit.ready_to_train():
        tween = create_tween().set_loops()
        tween.tween_property(self, "modulate", Color(1.7, 1.7, 1.7, 1.0), 0)
        tween.tween_property(self, "modulate", Color.WHITE, 1.0)
        return true
    else:
        if !tween:
            return false
        tween.kill()
        modulate = Color.WHITE
        tween = null
        return false
