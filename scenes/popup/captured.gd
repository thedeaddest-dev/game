extends PopupMain
class_name Captured

var regex = RegEx.new()
var miscrit: BattleMiscrit

signal closed

const colors = {1: Color.RED, 2: Color.WHITE, 3: Color.GREEN}

func _ready() -> void :
    regex.compile("^[a-zA-Z0-9 _]*$")
    %release.visible = !Server.Player.tutorial
    super._ready()


func setup(_miscrit: BattleMiscrit, stats: Dictionary):
    miscrit = _miscrit
    %name.text = miscrit.name
    %miscrit.setup(miscrit, 0)

    var fake_miscrit = Server.Player.get_fake_miscrit(miscrit.mId, stats)

    for stat in Constants.stat_keys:
        var stat_node = get_node("%" + "%s_val" % stat)
        var _rating = int(stats.get(stat))
        stat_node.text = "%d" % fake_miscrit.stats[stat]
        stat_node.add_theme_color_override("font_color", colors[_rating])
        get_node("%" + "%s_rating" % stat).setup(_rating)

    var rating = fake_miscrit.get_rating()
    var rating_color = Utils.get_rating_color(rating)
    %rating.text = tr("UNEW_MISCRIT_RATING") % rating
    %rating.add_theme_color_override("font_color", rating_color)
    %rating.add_theme_color_override("font_outline_color", rating_color.darkened(0.7))


func _on_rename_pressed() -> void :
    %rename.visible = false
    %name.editable = true
    %name.caret_column = miscrit.name.length()
    %name.grab_focus()


func _on_name_text_changed(text: String) -> void :
    %continue.disabled = %name.text.length() == 0
    %continue.modulate.a = 0.5 if %continue.disabled else 1.0

    var cursor_pos = %name.caret_column
    var valid = Utils.get_filtered_text(regex, text, cursor_pos)

    %name.text = valid[0]
    %name.caret_column = cursor_pos - valid[1]


func _on_continue_pressed() -> void :
    var nick = %name.text
    if nick == miscrit.name:
        nick = ""
    await Server.send_battle_state(BattleEnum.Opcode.CAPTURE_CONTINUE, {"name": nick, "keep": true})
    miscrit.mark_captured()
    super._on_exit_pressed()
    closed.emit()


func _on_release_pressed() -> void :
    await Main.show_popup(
        tr("URELEASE_ARE_YOU_SURE_YOU_WANT_TO_RELEASE") % miscrit.get_name(), 
        tr("GRELEASE"), 
        tr("GYES"), 
        true, 
        tr("GNO"), 
        release, 
        func(): return
    )

func release():
    miscrit.captured = false
    await Server.send_battle_state(BattleEnum.Opcode.CAPTURE_CONTINUE, {"name": "", "keep": false})
    super._on_exit_pressed()
    closed.emit()
