extends TextureProgressBar
class_name HpBarSmall

var HIGH_TEXTURE = load("res://assets/scenes/battle/v2/HPBarFillHighCollapsed.png")
var MED_TEXTURE = load("res://assets/scenes/battle/v2/HPBarFillLowCollapsed.png")
var LOW_TEXTURE = load("res://assets/scenes/battle/v2/HPBarFillVeryLowCollapsed.png")

func setup(miscrit: Variant):
    if miscrit.chp == 0:
        visible = false
        return
    else:
        visible = true

    max_value = int(miscrit.stats.hp)
    value = clamp(miscrit.chp, 0, max_value)

    var pct = value / max_value

    if pct < 0.66 and pct > 0.33:
        texture_progress = MED_TEXTURE
    elif pct <= 0.33:
        texture_progress = LOW_TEXTURE
    else:
        texture_progress = HIGH_TEXTURE
