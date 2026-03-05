extends TextureRect
class_name BattleContainer

@onready var xp_bar: XpBar = %xp_bar
@onready var hp_bar: HpBar = %hp_bar
@onready var avatar: TextureRect = %avatar

var miscrit: PlayerMiscrit
var normal_bg = load("res://assets/scenes/battle/MiscritInfoBG.png")

func setup(_miscrit: PlayerMiscrit) -> void :
    miscrit = _miscrit
    hp_bar.update(miscrit)
    xp_bar.update(miscrit)
    %avatar.setup(miscrit, false)
    %element_icon.element = miscrit.metadata.element
    %element_icon.update()
    %name.text = miscrit.get_name()
    %name.update()


func darken():
    if miscrit.chp <= 0:
        self_modulate = Color(0.55, 0.55, 0.55, 1.0)
