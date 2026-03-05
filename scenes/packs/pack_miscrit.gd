extends Node2D
class_name PackMiscrit

@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal ready_to_spawn

const PACK_RARITY_MAP = {"Common": Color(0.481, 0.449, 0.502), "Rare": Color(0.173, 0.426, 0.913), "Epic": Color(0.0, 0.563, 0.053), "Exotic": Color(0.794, 0.0, 0.62), "Legendary": Color(0.977, 0.636, 0.15)}

func setup(miscrit: PlayerMiscrit):
    HttpService.image_loaded.connect(fix_offset)
    await Utils.sleep(0.1)
    HttpService.load_miscrit_sprite($sprite, miscrit.metadata, 0, -1, 150, "miscrits")
    %name.text = miscrit.get_name()
    %rarity.text = miscrit.metadata.rarity
    %rarity.add_theme_color_override("font_color", PACK_RARITY_MAP[miscrit.metadata.rarity])
    %rating.setup(miscrit)

func fix_offset(id: int):
    if id != $sprite.get_instance_id():
        return
    $sprite.offset.y = - ($sprite.texture.get_size().y / 2)
    $sprite.position = Vector2(0, 0)
    ready_to_spawn.emit()

func play_animation(animation_name: String) -> void :
    $AnimationPlayer.play(animation_name)
    if animation_name == "spawn":
        SoundManager.play_once("ui/train_select")

func set_overlay(code: String = "white"):
    BattleAnimator.set_overlay($sprite, code)
