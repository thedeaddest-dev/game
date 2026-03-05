extends HBoxContainer
class_name MiscripediaAbility

var tooltip: TextureRect
var tooltip_offset = Vector2(0, 1)


func _ready():
    mouse_entered.connect(_show_tooltip)
    mouse_exited.connect(_hide_tooltip)

    var tooltip_scene = preload("res://scenes/common_ui/abilities/ability_tooltip.tscn")
    tooltip = tooltip_scene.instantiate()
    tooltip.visible = false
    tooltip.top_level = true
    tooltip.z_index = 4
    add_child(tooltip)


func format_ability_name(text: String) -> String:
    var first_space = text.find(" ")
    if first_space == -1:
        return text

    var second_space = text.find(" ", first_space + 1)
    if second_space == -1:
        return text.substr(0, first_space) + "\n" + text.substr(first_space + 1)

    var third_space = text.find(" ", second_space + 1)
    if third_space == -1:
        var first_word = text.substr(0, first_space)
        var second_word = text.substr(first_space + 1, second_space - first_space - 1)
        var third_word = text.substr(second_space + 1)

        var first_line = first_word + " " + second_word
        if first_line.length() <= 10 and third_word.length() <= 10:
            return first_line + "\n" + third_word

        var second_line = second_word + " " + third_word
        if first_word.length() <= 10 and second_line.length() <= 10:
            return first_word + "\n" + second_line

        return first_word + "\n" + second_word + "\n" + third_word

    return text.substr(0, second_space) + "\n" + text.substr(second_space + 1)


func setup(ability: Ability, disabled: bool):
    %icon.ability_type = ability.get_icon()
    %icon.update()

    if disabled:
        modulate.a = 0.5
        mouse_default_cursor_shape = Control.CURSOR_ARROW
        mouse_filter = Control.MOUSE_FILTER_IGNORE
    else:
        modulate.a = 1
        mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        mouse_filter = Control.MOUSE_FILTER_STOP

    var ability_name: String = ability.get_display_name()

    if ability_name.contains(" "):
        %name.text = format_ability_name(ability_name)
    else:
        if ability_name.length() >= 10 and ability_name.length() < 13:
            %name.text = ability_name.substr(0, 6) + "-\n" + ability_name.substr(6)
        elif ability_name.length() >= 13:
            %name.text = ability_name.substr(0, 8) + "-\n" + ability_name.substr(8)
        else:
            %name.text = ability_name
    %name._update_font_size()

    pivot_offset = size / 2

    tooltip.setup(ability, false, true)


func _show_tooltip():
    tooltip.visible = true
    var button_top_center = Vector2(global_position.x + (size.x / 2), global_position.y)
    var tooltip_position = button_top_center
    tooltip_position.y -= (tooltip.size.y + tooltip_offset.y)
    tooltip_position.x -= tooltip.size.x / 2
    tooltip.global_position = tooltip_position


func _hide_tooltip():
    tooltip.visible = false
