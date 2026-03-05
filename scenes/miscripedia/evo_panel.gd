extends Button
class_name EvoPanel

var disabled_color = Color("#A06A3C")
var active_color = Color("#682903")


func setup(miscrit: Miscrit, evo_id: int, selected_id: int):
    var color = active_color
    var evo_color = Color.WHITE
    var outline = 10
    var seen = miscrit.seen_evos[evo_id]

    if seen:
        %name.set_text(miscrit.get_display_name(evo_id))
        %name._check_line_count()
    else:
        %name.set_text("?????")

    %avatar.texture_normal = null
    %avatar.setup(miscrit, evo_id, evo_id != selected_id)
    %evolution.text = tr("UMISCRIPEDIA_EVOLUTION") % (evo_id + 1)
    if evo_id != selected_id:
        color = disabled_color
        evo_color = disabled_color
        outline = 0

    %evolution.add_theme_color_override("font_color", color)
    %name.add_theme_color_override("font_color", evo_color)
    %name.add_theme_constant_override("outline_size", outline)
    disabled = evo_id == selected_id
