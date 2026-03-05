extends Node2D
var miscrit_name: String = ""


func setup(selected_miscrit: PlayerMiscrit, _evo: Variant = null):
    var evo = _evo if _evo != null else selected_miscrit.get_evo()
    HttpService.load_miscrit( %Sprite2D, "texture", selected_miscrit.metadata, evo, "house")
    miscrit_name = selected_miscrit.get_name(evo)
    play_animation_with_delay()


func play_animation_with_delay():
    await Utils.sleep(randf() * 2)
    %AnimationPlayer.play("idle")


func fix_offset():
    if %Sprite2D.texture != null:
        %Sprite2D.offset.y = - %Sprite2D.texture.get_size().y
        %Sprite2D.offset.x = - %Sprite2D.texture.get_size().x / 2


func _on_capture_mouse_mouse_entered() -> void :
    self.modulate = Color(1.2, 1.2, 1.2)
    UiManager.spawn_tooltip(miscrit_name)


func _on_capture_mouse_mouse_exited() -> void :
    self.modulate = Color(1, 1, 1)
    UiManager.delete_tooltip()
