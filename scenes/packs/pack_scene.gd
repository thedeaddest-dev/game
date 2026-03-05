extends PopupMain
class_name OpenPack

@onready var box_animation_player: AnimationPlayer = $bg / popup / box / AnimationPlayer
@onready var message_animation_player: AnimationPlayer = $bg / popup / message / AnimationPlayer
@onready var positions: Node2D = $bg / popup / positions

var received_miscrits: Array[PlayerMiscrit]
var box_opened: bool = false
var current_miscrit_index: int = 0
var loaded_miscrits: Array[int] = []

func setup(miscrits: Array[PlayerMiscrit], type: String):
    %box.texture = load("res://assets/scenes/common/%s.png" % type)
    received_miscrits = miscrits
    while current_miscrit_index < received_miscrits.size():
        spawn_miscrit(current_miscrit_index)

func _on_close_pressed() -> void :
    SoundManager.play_current_main()
    super._on_exit_pressed()

func _ready() -> void :
    SoundManager.fadeout_main()
    %continue.position.y -= 50
    super._ready()

func _on_input_captured() -> void :
    if !box_opened:
        if box_animation_player.current_animation == "loop":
            animate_box_opening()
    else:
        spawn_miscrit(current_miscrit_index)

func animate_box_opening():
    UiManager.block_all_inputs("opening_box")
    box_animation_player.play("open")
    SoundManager.play_once("ui/trainer_rank")
    await box_animation_player.animation_finished
    box_opened = true
    UiManager.release_inputs_block("opening_box")
    spawn_all_miscrits()

func spawn_all_miscrits() -> void :
    var counter = 0
    while loaded_miscrits.size() != received_miscrits.size() or counter < 10:
        await Utils.sleep(0.1)
        counter += 1

    await spawn()
    animate_final()

func spawn_miscrit(index: int):
    if current_miscrit_index >= received_miscrits.size():
        return
    var miscrit: PlayerMiscrit = received_miscrits[index]
    var node: PackMiscrit = load("res://scenes/packs/pack_miscrit.tscn").instantiate()
    positions.add_child(node)
    node.setup(miscrit)
    node.position = positions.get_child(index).position
    current_miscrit_index += 1
    await node.ready_to_spawn
    loaded_miscrits.append(index)

func spawn():
    for node in positions.get_children():
        if ["0", "1", "2", "3", "4"].has(node.name):
            continue
        node.play_animation("spawn")
        await node.animation_player.animation_finished
        node.play_animation("info_spawn")
        await node.animation_player.animation_finished
        node.play_animation("breath")

func animate_final():
    SoundManager.play_once("ui/arena_achievement")
    %continue.visible = true
    %close.visible = true
    var tween = get_tree().create_tween()
    tween.tween_property( %continue, "position:y", %continue.position.y + 50, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
    message_animation_player.play("spawn")
