extends PopupMain
class_name ConfirmCapture

signal confirm

var attempt_cost: int = 10

func _ready():

    if Server.Player.left_traits.has(150):
        attempt_cost = 5

    %cost.text = tr("UCONFIRM_CAPTURE_PRICE") % attempt_cost
    super._ready()


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_capture_pressed() -> void :
    _on_close_pressed()
    if Server.Player.platinum < attempt_cost:
        Main.show_popup("You do not have enough Platinum for this capture")
    else:
        Server.Player.set_prop("platinum", Server.Player.platinum - attempt_cost)
        confirm.emit()
