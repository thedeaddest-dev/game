extends PopupMain
class_name NewMiscrit

const colors = {1: Color.RED, 2: Color.WHITE, 3: Color.GREEN}

var miscrit: PlayerMiscrit

func setup(_miscrit: PlayerMiscrit, type: String):
    miscrit = _miscrit
    if type == "new":
        %header.text = tr("UNEW_MISCRIT_RECEIVED_MISCRIT")
    %header.update()
    HttpService.load_miscrit( %miscrit, "texture", miscrit.metadata, 0, "miscrits")
    %name.text = miscrit.get_name()
    %name.update()
    for stat in Constants.stat_keys:
        var stat_node = get_node("%" + "%s_val" % stat)
        var _rating = miscrit.get(stat)
        stat_node.text = "%d" % miscrit.stats[stat]
        stat_node.add_theme_color_override("font_color", colors[_rating])
        get_node("%" + "%s_rating" % stat).setup(_rating)

    var rating = miscrit.get_rating()
    var rating_color = Utils.get_rating_color(rating)
    %rating.text = tr("UNEW_MISCRIT_RATING") % rating
    %rating.add_theme_color_override("font_color", rating_color)
    %rating.add_theme_color_override("font_outline_color", rating_color.darkened(0.7))


func _on_close_pressed() -> void :
    super._on_exit_pressed()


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
    UiManager.block_all_inputs("release")
    %release.toggle_loading()
    var res = await Server.rpc_call("release_miscrit", {"miscritId": miscrit.id}, true)
    if not res["success"]:
        await Main.show_popup(tr("UTRAIN_RELEASE_FAILED"))
        %release.toggle_loading()
    else:
        Server.Player.release(miscrit.id)
        Server.Player.set_prop("team", Server.Player.team)
        Server.Player.set_prop("miscrits", Server.Player.miscrits)
        _on_close_pressed()
    UiManager.release_inputs_block("release")
