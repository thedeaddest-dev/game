extends DefaultButton
class_name LevelTrait

@export var side: String
@export var unlocked: bool
@export var opposite_unlocked: bool

var level: int

func _ready() -> void :
    super._ready()


func setup(_level: int, data: Dictionary):
    level = _level
    %name.text = tr(data.name)
    %desc.text = tr(data.description)
    %dropdown.visible = !opposite_unlocked or unlocked
    %dropdown_plat.visible = opposite_unlocked and !unlocked
    if !unlocked:
        %dropdown.text = tr("ULEVEL_TRAITS_CHOOSE") % %name.text
        %NinePatchRect.texture = load("res://assets/scenes/level/%s.png" % ("TraitBGUnlearned" if side == "LEFT" else "TraitBGUnlearnedR"))
        %name.add_theme_color_override("font_color", Color("#1e3447"))
        %desc.add_theme_color_override("font_color", Color("#1e3447"))
        mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    else:
        %dropdown.text = tr("ULEVEL_TRAITS_ALREADY_LEARNED")
        %NinePatchRect.texture = load("res://assets/scenes/level/%s.png" % ("TraitBGLearned" if side == "LEFT" else "TraitBGLearnedR"))
        %name.add_theme_color_override("font_color", Color("#695510"))
        %desc.add_theme_color_override("font_color", Color("#695510"))
        disable_trait(true)
    %icon.texture = load("res://assets/scenes/level/traits/%s.png" % data.icon)


func _on_pressed() -> void :
    if unlocked:
        return
    var message = ""
    if opposite_unlocked:
        if Server.Player.platinum < 250:
            Main.show_popup(tr("ULEVEL_TRAITS_NOT_ENOUGH_PLAT") % %name.text)
            return
        message = tr("ULEVEL_TRAITS_ARE_YOU_SURE_PURCHASE") % %name.text
    else:
        message = tr("ULEVEL_TRAITS_ARE_YOU_SURE_CHOOSE") % %name.text
    await Main.show_popup(
        message, 
        tr("GCONFIRM"), 
        tr("GYES"), 
        true, 
        tr("GNO"), 
        unlock, 
        func(): return
    )


func unlock():
    UiManager.block_all_inputs("trait")
    var method = "buy_trait" if opposite_unlocked else "unlock_trait"
    var res = await Server.rpc_call(method, {"level": level, "side": side}, true)
    if not res["success"]:
        Main.show_popup(tr("ULEVEL_TRAITS_ERROR"))
    else:
        if opposite_unlocked:
            Server.Player.set_prop("platinum", Server.Player.platinum - 250)
        Server.Player.unlock_trait(level, side)
    UiManager.release_inputs_block("trait")


func disable_trait(_unlocked: bool = false):
    if not _unlocked:
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        %NinePatchRect.modulate = Color(0.7, 0.7, 0.7, 0.9)
        %dropdownbg.visible = false
        disabled = true
    else:
        disabled = false
        mouse_filter = Control.MOUSE_FILTER_STOP
    mouse_default_cursor_shape = Control.CURSOR_ARROW


func _on_mouse_entered():
    UiTweenAnimator.animate_property( %dropdownbg, "position:y", 58, 0.13)
    if not unlocked:
        modulate = Color(1.2, 1.2, 1.2, 1.0)


func _on_mouse_exited():
    UiTweenAnimator.animate_property( %dropdownbg, "position:y", 34, 0.13)
    super._on_mouse_exited()


func _on_button_down():
    if not unlocked:
        %items.position.y += 1
        super._on_button_down()


func _on_button_up():
    if not unlocked:
        %items.position.y -= 1
        super._on_button_up()
