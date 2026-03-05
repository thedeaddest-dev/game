extends BaseCharacterBody2D

@onready var timer: Timer = $click_again_toggle
@onready var camera_2d: Camera2D = $Camera2D

var toggle = false
var searching_object = null
var staying_walking: Array[float] = [0, 0]
var allow_click = true
var mudd_entered = false
var is_searching = false

var foot_step_id: int = 1
var foot_step_path: String = "grass"



signal search_completed


func _ready():
    WorldManager.player = self
    WorldManager.player_ready.emit()
    set_speed()
    Server.Player.trait_unlocked.connect(set_speed)

    body.update_player_visual(Server.Player.avatar)
    Server.Player.avatar_updated.connect(body.update_player_visual.bind(Server.Player.avatar))

    await Utils.sleep(0.2)
    navigate_ready()

func set_speed():
    if Server.Player.left_traits.has(30):
        speed = 300 * 1.35
    else:
        speed = 300

func toggled_check() -> void :
    if toggle:
        timer.set_wait_time(0.1)
        new_target(get_global_mouse_position())


func move_me_down():
    toggle = true
    timer.set_wait_time(0.1)


func move_me_up():
    toggle = false
    timer.set_wait_time(0.1)
    if position.distance_to(get_global_mouse_position()) < 30:
        return
    new_target(get_global_mouse_position())


func new_target(Position):
    if get_tree().get_root().has_node("tutorial"):
        return
    if !allow_click:
        return
    searching_object = null
    super (Position)

func new_target_search(Position):
    super.new_target(Position)

func stop():
    super.stop()
    toggle = false


func handle_staying_state(delta) -> void :
    staying.emit()
    body.play("idle_" + side)
    staying_walking[1] += 1 * 60 * delta
    staying_walking[0] = 0
    foot_step_id = 1


func update_animation_and_side(delta) -> void :
    var move_direction = rad_to_deg(get_move_position().angle_to_point(global_position))
    if move_direction > -90 and move_direction < 90:
        rotate_player("l")
    else:
        rotate_player("r")
    side = "back" if move_direction > 0 and move_direction < 180 else "front"
    body.play("run_" + side)
    if int(staying_walking[0] - 5) % 22 == 0 and staying_walking[0] != 0:
        SoundManager.play_once("world_sfx/footsteps/fs_%s%s" % [foot_step_path, foot_step_id], "Footstep")
        foot_step_id += 1
        if foot_step_id == 5:
            foot_step_id = 1
    staying_walking[0] += 1 * 60 * delta
    staying_walking[1] = 0


func change_side(new_side: String):
    side = new_side


func _on_main_ui_animator_timeout() -> void :
    if staying_walking[0] > 30:
        UiManager.main_ui_play("disappear")
    elif staying_walking[1] > 30:
        UiManager.main_ui_play("appear")


func enable_camera():
    camera_2d.enabled = true


func search():
    is_searching = true
    var node = load("res://scenes/world/common/search_bar.tscn").instantiate()
    self.add_child(node)
    node.position = Vector2(-68, -163)
    node.animation_player.play("searching")

    node.animation_player.animation_finished.connect(_on_search_animation_finished)

func _on_search_animation_finished(_anim_name):
    is_searching = false
    search_completed.emit()


func _unhandled_input(_event):
    if _event.is_action_pressed("Click"):
        move_me_down()
    elif _event.is_action_released("Click"):
        move_me_up()


func heal():
    $heal_emitter.emitting = true
    $heal_emitter_behind.emitting = true
    await get_tree().create_timer(3).timeout
    SoundManager.play_current_main()


func _on_mudd_entered():
    foot_step_path = "mud"
    new_target(Vector2(position.x - 646, position.y + 476))
    allow_click = false
    ignore_nav = true
    var speed_save: float = speed
    speed = 140

    await staying
    speed = speed_save
    ignore_nav = false
    allow_click = true
    foot_step_path = "dirt"


func _on_check_and_move_timeout() -> void :
    var x = 0
    var y = 0
    if Input.is_action_pressed("left"):
        x = -30
    if Input.is_action_pressed("right"):
        x = 30
    if Input.is_action_pressed("front"):
        y = -30
    if Input.is_action_pressed("back"):
        y = 30
    if x != 0 or y != 0:
        x += 1
        y -= 1
        if !UiManager.ui_blocked():
            new_target(position + Vector2(x, y))


func animate_camera(time: float):
    var tween = create_tween()
    tween.tween_property($Camera2D, "position", Vector2(0, 0), time).set_ease(Tween.EASE_IN_OUT)

func look_at_position(look_position: Vector2):
    var angle = self.position.angle_to_point(look_position)
    var angle_in_degrees = rad_to_deg(angle)
    if angle_in_degrees <= 0:
        angle_in_degrees = 360 + angle_in_degrees
    var x = "l"
    var y = "front"
    if angle_in_degrees > 0 and angle_in_degrees <= 90:
        x = "r"
        y = "front"
    elif angle_in_degrees <= 180:
        x = "l"
        y = "front"
    elif angle_in_degrees <= 270:
        x = "l"
        y = "back"
    elif angle_in_degrees <= 360:
        x = "r"
        y = "back"
    WorldManager.player.rotate_player(x)
    WorldManager.player.change_side(y)
    pass

func animate_text(text: String):
    if !is_instance_valid(WorldManager.location_node):
        return
    var node = Label.new()
    node.size.x = 269.0
    node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    WorldManager.location_node.add_child.call_deferred(node)
    var text_position: Vector2 = self.global_position + Vector2(-269 / 2, -50)
    node.global_position = text_position
    node.z_index = 1
    node.add_theme_font_size_override("font_size", 21)
    node.modulate.a = 0.0
    node.text = text

    await get_tree().process_frame

    var tween = create_tween()
    tween.tween_property(node, "modulate:a", 1.0, 0.3)
    tween.parallel().tween_property(node, "global_position", text_position + Vector2(0, -50), 1.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(node, "modulate:a", 0.0, 0.3).set_delay(1.0)
    await tween.finished
    node.queue_free()

var dragging_camera: bool = false
func drag_camera(distance: float, times: int, time_per_drag: float):
    if dragging_camera:
        return

    dragging_camera = true
    camera_2d.position_smoothing_enabled = false

    var tween: Tween = create_tween()
    for time in times:
        var target: Vector2 = Vector2(randf_range( - distance * 2, distance * 2), distance if time % 2 == 0 else - distance)
        tween.tween_property(camera_2d, "position", target, time_per_drag)
    tween.tween_property(camera_2d, "position", Vector2.ZERO, time_per_drag)
    await tween.finished

    camera_2d.position_smoothing_enabled = true
    dragging_camera = false
