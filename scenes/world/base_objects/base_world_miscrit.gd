extends Node2D
@export var path: String = ""


func _ready() -> void :
    HttpService.load_texture( %Sprite2D, "texture", path, "house")
    play_animation_with_delay()


func play_animation_with_delay():
    await get_tree().create_timer(randf() * 2).timeout
    %AnimationPlayer.play("idle")


func fix_offset():
    if %Sprite2D.texture != null:
        %Sprite2D.offset.y = - %Sprite2D.texture.get_size().y
        %Sprite2D.offset.x = - %Sprite2D.texture.get_size().x / 2
