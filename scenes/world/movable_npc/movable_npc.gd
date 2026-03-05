extends BaseCharacterBody2D

signal reached_point
signal finished_path

@export var outfit: String = ""
@export var hair: String = ""
@export var skin: String = ""


func _ready():
    body.update_player_visual(
        {"gender": "male", "outfit": outfit, "hair": hair, "skin": Color(skin)}
    )
    await get_tree().process_frame
    navigate_ready()


func play_targets(targets_to_play: Array):
    for target in targets_to_play:
        await new_target(target)
    finished_path.emit()


func new_target(Position):
    target_position = Position
    await reached_point


func _process(delta: float) -> void :
    if not ready_to_navigate:
        return
    if update_target_and_check_reached(delta):
        return
    move_towards_next_point(delta)
    update_animation_and_side(delta)


func teleport(new_position: Vector2):
    self.position = new_position


func handle_staying_state(delta) -> void :
    reached_point.emit()
    body.play("idle_" + side)


func navigate_ready():
    ready_to_navigate = true
