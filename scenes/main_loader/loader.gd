extends Control

@onready var progress_bar: TextureProgressBar = $bg / ProgressBar
@onready var steps: VBoxContainer = $bg / ProgressBar / steps

@onready var bg: TextureRect = %bg
@onready var warning: TextureButton = $warning


var total_steps: int = 3
var current_step: int = 0
var load_finished: bool = false
var elapsed_time: float = 0.0
var steps_map: Dictionary[String, String] = {"server": "ULOADER_SERVER", "animations": "ULOADER_ANIMATIONS", "data": "ULOADER_DATA"}

func _ready() -> void :
    SoundManager.play_main("main_loader")
    Ui.visible = false
    if !Settings.get_setting("epilepsy_warning", false):
        spawn_warning()
    else:
        spawn_loader()

func spawn_warning():
    warning.visible = true
    UiTweenAnimator.node_fadein_dark(warning)

func _on_warning_pressed() -> void :
    if elapsed_time < 1:
        return
    Settings.add_setting("epilepsy_warning", true)
    await UiTweenAnimator.node_fadeout_dark(warning)
    warning.visible = false
    spawn_loader()


func spawn_loader() -> void :
    bg.visible = true
    UiTweenAnimator.node_fadein_dark(bg)
    check_downtime()
    check_cache()
    check_animations()
    for child in steps.get_children():
        child.text = tr(steps_map[str(child.name)])
        animate_text(child)

func check_cache() -> void :
    DataService.check_cache()
    var success = await DataService.finished
    if not success:
        Main.show_popup(
            tr("GLOADER_ERRORS_STARTUP"), 
            tr("GERROR"), 
            tr("GQUIT"), 
            false, 
            null, 
            get_tree().quit
        )
    else:
        await delete_step("data")
        current_step += 1

func check_animations() -> void :
    if Server.staging and FileAccess.file_exists("user://image_cache_dev/animations.pck"):
        BattleAnimator.main_animations_package_exist("user://image_cache_dev/animations.pck")
        BattleAnimator.sound_package_exist("user://image_cache_dev/sounds.pck")
        var animations_config = str_to_var(FileAccess.open("user://image_cache_dev/animations_config.json", FileAccess.READ).get_as_text())
        BattleAnimator.self_forbidden = animations_config["self_forbidden"]
        BattleAnimator.links = animations_config["links"]
    else:
        BattleAnimator.get_config()

        var elapsed: float = 0.0
        var step: float = 0.25
        var max_elapsed: float = 5.0
        while (elapsed < max_elapsed):
            if BattleAnimator.animations_loaded:
                break
            await Utils.sleep(step)
            elapsed += step

    await delete_step("animations")
    current_step += 1

func check_downtime() -> void :
    ServerStatus.check_for_downtime()
    var status = await ServerStatus.has_downtime
    if status == true:
        Main.show_popup(
            tr("GLOADER_ERRORS_MAINTENANCE"), 
            tr("GDOWNTIME"), 
            tr("GQUIT"), 
            false, 
            null, 
            get_tree().quit
        )
    else:
        await delete_step("server")
        current_step += 1

func delete_step(step_name: String):
    var child = get_node_or_null("bg/ProgressBar/steps/%s" % [step_name])
    if child:
        var tween: Tween = get_tree().create_tween()
        tween.tween_property(child, "modulate:a", 0.0, 0.4)
        await tween.finished
        child.queue_free()

func animate_text(child):
    var tween: Tween = child.create_tween().set_loops()
    var base_text: String = child.text
    tween.tween_callback(set_text.bind(child, base_text))
    tween.tween_callback(set_text.bind(child, base_text + ".")).set_delay(0.2)
    tween.tween_callback(set_text.bind(child, base_text + "..")).set_delay(0.2)
    tween.tween_callback(set_text.bind(child, base_text + "...")).set_delay(0.2)
    tween.tween_callback(set_text.bind(child, base_text + "..")).set_delay(0.16)
    tween.tween_callback(set_text.bind(child, base_text + ".")).set_delay(0.2)
    tween.tween_callback(set_text.bind(child, base_text)).set_delay(0.16)

func set_text(child, text: String):
    child.text = text

func calculate_progress():
    return 100.0 / total_steps * current_step


func _process(delta: float) -> void :
    elapsed_time += delta
    if load_finished:
        return
    var progress = calculate_progress()
    if current_step >= total_steps:
        progress_bar.value = 100
        load_finished = true
        on_load_finished()
    elif abs(progress_bar.value - progress) < 5:
        progress_bar.value = progress
    else:
        progress_bar.value = lerp(progress_bar.value, progress, 6 * delta)


func on_load_finished():
    var tween: Tween = get_tree().create_tween()
    tween.tween_property(self, "modulate", Color(0.0, 0.0, 0.0), 0.4)
    await tween.finished
    get_tree().change_scene_to_file("res://scenes/login/login.tscn")
