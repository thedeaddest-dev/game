extends Control
class_name CaptureControl

@onready var capture_button: TextureButton = %capture

var tween: Tween
var owned: bool
var chance: int
var miscrit: BattleMiscrit

signal capture_pressed


func setup():
    if !capture_button.mouse_entered.is_connected(_mouse_entered):
        capture_button.mouse_entered.connect(_mouse_entered)
    if !capture_button.mouse_exited.is_connected(_mouse_exited):
        capture_button.mouse_exited.connect(_mouse_exited)
    if !capture_button.pressed.is_connected(_on_capture_pressed):
        capture_button.pressed.connect(_on_capture_pressed)


func set_opponent_miscrit(_miscrit: BattleMiscrit):
    miscrit = _miscrit
    owned = miscrit.metadata.captured_evos[0]


func toggle(lock: bool):
    capture_button.disabled = lock
    capture_button.mouse_default_cursor_shape = Control.CURSOR_ARROW if lock else Control.CURSOR_POINTING_HAND
    if lock:
        stop_flashing()
    elif !lock and !owned:
        start_flashing()
    modulate.a = 0.5 if lock else 1.0


func set_chance(_chance: int):
    chance = _chance
    visible = chance > 0
    clip_contents = chance == 0
    %capture_chance.text = "%d" % chance + "%"


func _on_capture_pressed():
    if miscrit.attempts > 0:
        var confirm: ConfirmCapture = load("res://scenes/popup/confirm_capture.tscn").instantiate()
        UiManager.add_node_to_ui(confirm)
        confirm.confirm.connect(_on_capture_confirmed)
    else:
        _on_capture_confirmed()


func _on_capture_confirmed():
    toggle(true)
    await Server.send_battle_state(BattleEnum.Opcode.CAPTURE, {})
    capture_pressed.emit()

func _mouse_entered():
    if not capture_button.disabled:
        if not chance:
            return
        var message: String = tr("GBATTLE_CAPTURE_CHANCE") % chance + "%"
        if not owned:
            message = tr("GBATTLE_NOT_YET_CAPTURED") + message
        UiManager.spawn_tooltip(message)
        modulate = Color(1.2, 1.2, 1.2)


func _mouse_exited():
    UiManager.delete_tooltip()
    if not capture_button.disabled:
        modulate = Color(1, 1, 1)


func start_flashing():
    tween = create_tween().set_loops()
    tween.tween_property(self, "modulate", Color(1.7, 1.7, 1.7, 1.0), 0)
    tween.tween_property(self, "modulate", Color.WHITE, 1.0)


func stop_flashing():
    if !tween:
        return
    tween.kill()
    modulate = Color.WHITE
    tween = null
