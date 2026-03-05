extends Panel
class_name LevelUpStat

@export var stat_key: String = "hp"
@export var rebonus: bool = false

var main_value: int
var current_value = 1
var previous_value = 0
var max_val: int
var is_animating = false
var timer: Timer
var roll_count = 0
var max_rolls = 40
var final_add_value: int
var current_tween: Tween
var skipped: = false

var flash_material: ShaderMaterial


func _ready():
    %name.text = tr(Constants.stat_names[stat_key]) + ":"
    %icon.texture = load("res://assets/scenes/common/stats/%s.png" % stat_key)
    setup_flash_material()


func setup_flash_material():

    flash_material = ShaderMaterial.new()
    flash_material.shader = preload("res://shaders/flash.gdshader")
    flash_material.set_shader_parameter("flash_intensity", 0.0)
    %bg_bonus.material = flash_material


func toggle_bonus(amount: int):
    SoundManager.play_once("ui/train_bonuspoint")

    %flash_overlay.modulate.a = 0
    %flash_overlay.visible = true

    var tween = create_tween()
    tween.set_parallel(true)


    tween.tween_property( %flash_overlay, "modulate:a", 1.0, 0.1)
    tween.chain().tween_property( %flash_overlay, "modulate:a", 0.0, 0.2)
    %bonus.text = "%+d" % amount

    tween.tween_callback(toggle).set_delay(0.1)


func toggle():
    %bg_normal.visible = true
    %bg_bonus.visible = true
    %bonus.visible = true


func setup(_current: int, _add: int, levels: int):
    skipped = false
    main_value = _current
    final_add_value = _add
    %current.text = "%d" % _current
    %arrow.visible = rebonus
    timer = Timer.new()
    timer.wait_time = 2.5
    timer.one_shot = true
    timer.timeout.connect(stop_rolling.bind(_add))
    max_val = 4 * levels if levels > 0 else 30
    add_child(timer)
    roll_count = 0
    start_rolling()


func roll_number():
    if is_animating:
        return

    previous_value = current_value
    current_value = get_new_number()
    animate_number()
    roll_count += 1


func get_new_number() -> int:
    var new_value = current_value
    while new_value == current_value:
        new_value = randi_range(0, max_val)
    return new_value


func get_animation_duration() -> float:
    var progress = float(roll_count) / max_rolls
    var start_speed = 0.01
    var end_speed = 0.4


    var eased_progress = progress * progress * progress
    return lerp(start_speed, end_speed, eased_progress)


func get_delay_duration() -> float:
    var progress = float(roll_count) / max_rolls
    var start_delay = 0.0
    var end_delay = 0.15

    var eased_progress = progress * progress * progress
    return lerp(start_delay, end_delay, eased_progress)


func animate_number():
    is_animating = true

    if current_tween and current_tween.is_valid():
        current_tween.kill()

    current_tween = create_tween()
    current_tween.set_ease(Tween.EASE_IN_OUT)
    current_tween.set_trans(Tween.TRANS_CUBIC)
    current_tween.parallel().tween_method(
        set_number, previous_value, current_value, get_animation_duration()
    )
    current_tween.finished.connect(_on_tween_finished)

func set_number(value: float):
    if skipped:
        return
    if rebonus:
        %add.text = "%d" % value
    else:
        %add.text = "%+d" % value

func _on_tween_finished():
    is_animating = false
    if timer and not timer.is_stopped() and roll_count < max_rolls:
        await get_tree().create_timer(get_delay_duration()).timeout
        roll_number()


func stop_rolling(_add: int):
    is_animating = true
    await get_tree().create_timer(0.1).timeout
    var tween = create_tween()
    tween.set_ease(Tween.EASE_OUT)
    tween.set_trans(Tween.TRANS_CUBIC)
    tween.tween_method(set_number, current_value, _add, 0.5)
    if rebonus and main_value > _add:
        %add.add_theme_color_override("font_color", Color("#FF5722"))

    await Utils.sleep(0.5)
    set_number(_add)
    if rebonus and main_value > _add:
        %add.add_theme_color_override("font_color", Color("#FF5722"))


func start_rolling():
    is_animating = false
    timer.start()
    roll_number()


func skip_to_final():
    skipped = true

    if timer:
        timer.stop()
        timer.queue_free()
        timer = null

    if rebonus:
        %add.text = str(final_add_value)
        if main_value > final_add_value:
            %add.add_theme_color_override("font_color", Color("#FF5722"))
    else:
        %add.text = "%+d" % final_add_value
