extends NinePatchRect
class_name TrainingOptions
@onready var buttons: VBoxContainer = $buttons



var miscrit: PlayerMiscrit

func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit


func spawn_node(scene: String, _rebonus: bool = false):
    var node = load("res://scenes/popup/%s.tscn" % scene).instantiate()
    UiManager.add_node_to_ui(node)
    node.setup(miscrit)


func _on_rename_pressed() -> void :
    visible = false
    spawn_node("rename")


func _on_release_pressed():
    visible = false
    if miscrit.fav:
        Main.show_popup(tr("UTRAIN_RELEASE_MISCRIT_IS_FAVORITED"))
        return

    if Server.Player.miscrits.size() == 1:
        return Main.show_popup(tr("UTRAIN_RELEASE_LASTMISCRITERROR"))
    elif Server.Player.team.has(miscrit.id) and Server.Player.team.size() == 1:
        return Main.show_popup(tr("UTRAIN_RELEASE_LASTMISCRITTEAMERROR"))

    spawn_node("release")


func _on_retrain_pressed():
    visible = false
    if miscrit.fav:
        Main.show_popup(tr("UTRAIN_RETRAIN_MISCRIT_IS_FAVORITED"))
        return

    if miscrit.level < 2:
        Main.show_popup(tr("UTRAIN_RETRAIN_LOWLEVELERROR"))
        return

    spawn_node("retrain")


func _on_rebonus_pressed():
    visible = false
    if miscrit.level != 35:
        Main.show_popup(tr("UTRAIN_REBONUS_MAXLEVELREQUIREDERROR"))
        return

    if miscrit.temp_rebonus != null:
        Server.Player.rebonus(miscrit.id, JSON.parse_string(miscrit.temp_rebonus))
    else:
        spawn_node("rebonus")


func _on_swap_pressed() -> void :
    visible = false
    if miscrit.level != 35:
        Main.show_popup(tr("UTRAIN_SWAP_BONUSES_MAXLEVELREQUIREDERROR"))
        return

    spawn_node("swap_bonus")
