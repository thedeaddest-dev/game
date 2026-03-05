@tool
extends Control
class_name MiscritAvatarV2

@export var show_rating: bool = false
@export var wild: bool = false

var miscrit: PlayerMiscrit

func _ready():
    modulate = Color(1.0, 1.0, 1.0)

func setup(_miscrit: PlayerMiscrit, _border: bool = false):
    miscrit = _miscrit
    var evo_id = miscrit.get_evo()
    %avatar.texture = null

    HttpService.load_miscrit( %avatar, "texture", miscrit.metadata, evo_id, "avatars", false)
    if miscrit.metadata.rarity:
        %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.metadata.rarity)
    else:
        %rarity.texture = null

    if miscrit.chp == 0:
        var _material = ShaderMaterial.new()
        _material.shader = preload("res://shaders/grayscale.gdshader")
        %avatar.material = _material
    else:
        modulate = Color(1.0, 1.0, 1.0)
        %avatar.material = null

    %rating.visible = show_rating
    if show_rating:
        %rating.setup(miscrit)
