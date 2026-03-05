extends Node2D
@onready var sprite: AnimatedSprite2D = $sprite



func _ready() -> void :
    var time = randf_range(1, 3) ** 2 / 2
    await get_tree().create_timer(time).timeout
    sprite.play()
