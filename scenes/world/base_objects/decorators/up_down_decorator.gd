extends BaseDecorator

@export var start_y_offset: float = 0
@export var max_up: float = 0
@export var time: float = 0
@export var random: bool = true

func anim():
    if random:
        start_y_offset = randf_range(5, 13)
        max_up = randf_range(14, 76.6)
        time = randf_range(3, 12)
    if start_y_offset == 0:
        start_y_offset = randf_range(5, 13)
    if max_up == 0:
        max_up = randf_range(14, 76.6)
    if time == 0:
        time = randf_range(3, 12)
    var start_y: float = sprite.position.y - start_y_offset
    var final_y: float = start_y - max_up

    var start_y_collision: float = collision_polygon.position.y - start_y_offset
    var final_y_collision: float = start_y_collision - max_up

    sprite.position.y = start_y
    collision_polygon.position.y = start_y_collision

    var tween = create_tween()

    tween.set_loops()
    tween.tween_property(sprite, "position:y", final_y, time / 2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(collision_polygon, "position:y", final_y_collision, time / 2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
    tween.tween_property(sprite, "position:y", start_y, time / 2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(collision_polygon, "position:y", start_y_collision, time / 2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
