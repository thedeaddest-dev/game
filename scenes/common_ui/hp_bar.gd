extends TextureProgressBar
class_name HpBar

@export var battle: bool = false

var LOW_HP_ICON = preload("res://assets/scenes/common/IconHealthLow.png")
var MED_HP_ICON = preload("res://assets/scenes/common/IconHealthMedium.png")
var HIGH_HP_ICON = preload("res://assets/scenes/common/IconHealthHigh.png")

var HIGH_HP_COLORS: Array = [Color("#1E8547"), Color("#ADD41E")]
var MEDIUM_HP_COLORS: Array = [Color("#FF5906"), Color("#FFCE00")]
var LOW_HP_COLORS: Array = [Color("#EC1C24"), Color("#FF5906")]


func update(miscrit: Variant):
    max_value = int(miscrit.stats.hp)
    value = clamp(miscrit.chp, 0, max_value)

    %hp.visible = !battle
    if max_value < 100000:
        %hp.text = "%d/%d" % [value, max_value]
    else:
        %hp.text = "%d" % value

    var pct = value / max_value
    var icon_texture
    var colors
    if pct < 0.66 and pct > 0.33:
        icon_texture = MED_HP_ICON
        colors = MEDIUM_HP_COLORS
    elif pct <= 0.33:
        icon_texture = LOW_HP_ICON
        colors = LOW_HP_COLORS
    else:
        icon_texture = HIGH_HP_ICON
        colors = HIGH_HP_COLORS

    %icon.texture = icon_texture
    var gradient = Gradient.new()
    gradient.set_color(0, colors[0])
    gradient.set_color(1, colors[1])
    var gradient_texture = GradientTexture1D.new()
    gradient_texture.gradient = gradient

    texture_progress = gradient_texture


func animate_update(miscrit: BattleMiscrit):
    var chp = clamp(miscrit.chp, 0, max_value)
    if max_value < 100000:
        %hp.text = "%d/%d" % [chp, max_value]
    else:
        %hp.text = "%d" % value
    var tween = Server.create_tween()
    tween.tween_property(self, "value", float(chp), 0.14).set_ease(Tween.EASE_IN_OUT)
    await tween.finished
    update(miscrit)
