extends DefaultButton
class_name BattlePotion

var potion: Potion
var miscrit: BattleMiscrit

func setup(_potion: Potion, _miscrit: BattleMiscrit):
    potion = _potion
    miscrit = _miscrit
    %name.text = potion.get_display_name()
    %name.update()
    %desc.text = potion.get_display_desc()
    %desc.update()
    %level.texture = load("res://assets/scenes/common/level%s.png" % potion.level)

    %image.texture = null
    HttpService.load_potion( %image, "texture", potion.name)
    %count.text = str(potion.quantity)
    disable()


func disable():
    if not miscrit:
        return
    disabled = potion.used or miscrit.level < potion.level or (miscrit.metadata.dual and potion.type == "Negate")
    %countbg.visible = !disabled
    modulate.a = 0.7 if disabled else 1.0
    mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN if disabled else Control.CURSOR_POINTING_HAND


func _on_mouse_entered():
    if not disabled:
        SoundManager.play_once("ui/button_roll")
        modulate = Color(1.2, 1.2, 1.2, 1.0)
        return

    if potion.used:
        tooltip = "You have already used %s in this battle" % potion.name
    elif miscrit.level < potion.level:
        tooltip = "%s does not meet the minimum level requirement to use this item" % miscrit.name
    elif miscrit.metadata.dual and potion.type == "Negate":
        tooltip = "Multi-element Miscrits cannot use this item"
    UiManager.spawn_tooltip(tooltip)


func _on_mouse_exited():
    if disabled:
        UiManager.delete_tooltip()
        return
    modulate = Color(1.0, 1.0, 1.0, 1.0)
