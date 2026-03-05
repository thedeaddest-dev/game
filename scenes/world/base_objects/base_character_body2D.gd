extends CharacterBody2D
class_name BaseCharacterBody2D

var ready_to_navigate = false
var target_position: Vector2
var speed: float = 300.0
var ignore_nav = false

var linear_velocity: Vector2 = Vector2.ZERO
var side = "back"

@onready var body: Body = $body
@onready var nav = $NavigationAgent2D

signal staying



func _process(delta: float) -> void :
    if not ready_to_navigate:
        target_position = global_position
        return
    if update_target_and_check_reached(delta):
        return
    if WorldManager.move_locked():
        stop()
        return
    move_towards_next_point(delta)
    update_animation_and_side(delta)


func calculate_total_distance() -> float:
    var path: PackedVector2Array = nav.get_current_navigation_path()
    var total_distance: float = 0.0
    if path.size() < 2:
        return total_distance
    for i in range(1, path.size()):
        total_distance += path[i].distance_to(path[i - 1])
    return total_distance

func update_target_and_check_reached(delta) -> bool:
    var distance_to_next_point = global_position.distance_to(get_move_position())

    var move_distance = speed * delta
    if distance_to_next_point <= move_distance:
        global_position = get_move_position()
        handle_staying_state(delta)
        return true

    return false


func handle_staying_state(_delta) -> void :
    staying.emit()
    body.play("idle_" + side)


func get_move_position():
    if !ignore_nav:
        return nav.get_next_path_position()
    else:
        return target_position


func move_towards_next_point(delta: float) -> void :
    global_position += global_position.direction_to(get_move_position()) * speed * delta


func update_animation_and_side(_delta) -> void :
    var move_direction = rad_to_deg(get_move_position().angle_to_point(global_position))
    if move_direction > -90 and move_direction < 90:
        rotate_player("l")
    else:
        rotate_player("r")
    side = "back" if move_direction > 0 and move_direction < 180 else "front"
    body.play("run_" + side)


func new_target(Position):
    target_position = Position
    nav.target_position = target_position


func new_target_kill(Position):
    stop()
    new_target(Position)


func teleport(new_position: Vector2):
    self.global_position = new_position
    stop()


func stop():
    target_position = global_position
    nav.target_position = target_position


func rotate_player(direction):
    if direction == "l":
        body.set_scale(Vector2(-1, 1))
    else:
        body.set_scale(Vector2(1, 1))


func navigate_ready():
    ready_to_navigate = true
    stop()
