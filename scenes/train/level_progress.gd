extends Panel
class_name LevelProgress

@onready var evo1 = $evo1 / avatar
@onready var evo2 = $evo2 / avatar
@onready var progress = $progress


func _get_gradient_point(level: int) -> float:
    return float(level % 10) / 10


func _get_progress(level: int) -> float:
    if level % 10 == 0:
        return 100
    else:
        return (level % 10) * 10


func setup(miscrit: PlayerMiscrit, from: int):
    evo1.texture = null
    evo2.texture = null

    if from >= 30:
        evo2.texture = load("res://assets/scenes/miscripedia/MiscritUnknown.png")
    else:
        HttpService.load_miscrit(
            evo2, "texture", miscrit.metadata, min(3, int(from / 10 + 1)), "avatars"
        )

    HttpService.load_miscrit(evo1, "texture", miscrit.metadata, int(from / 10), "avatars")

    var gradient = Gradient.new()
    gradient.add_point(0, Color("#328B45"))
    gradient.add_point(_get_gradient_point(from), Color("#7AB537"))

    gradient.add_point(_get_gradient_point(from), Color("#D9F55E"))
    gradient.add_point(1, Color("#D9E039"))

    var gradient_texture = GradientTexture2D.new()
    gradient_texture.repeat = false
    gradient_texture.width = 256
    progress.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    gradient_texture.gradient = gradient
    progress.texture_progress = gradient_texture
    progress.value = _get_progress(miscrit.level)
