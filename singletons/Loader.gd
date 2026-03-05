extends CanvasLayer

@onready var control: Control = $Control
@onready var progress_bar: TextureProgressBar = $Control / ProgressBar
@onready var bg: TextureRect = %bg
@onready var black: ColorRect = $Control / black

signal scene_loaded
signal loading_started

var _loading: bool = false
var loading_full = false
var api_steps = 1
var completed_steps = 0.0
var target_scene_path: String = ""
var scene_load_progress: float = 0
var load_scene_requested = false
var load_scene_complete = false
var black_fadein_needed = true
var run_ms: float = 0.0
var loading_battle_scene: bool = false
var INSTANT_LOAD: bool = true

func _ready():
    DisplayServer.window_set_min_size(Vector2i(1152, 648))
    progress_bar.value = 0
    control.visible = false


func _process(delta: float) -> void :
    run_ms += delta
    var progress = calculate_progress()
    if abs(progress_bar.value - progress) < 5:
        progress_bar.value = progress
    else:
        progress_bar.value = lerp(progress_bar.value, progress, 6 * delta)
    if !_loading:
        return

    if (
        _loading
        and (
            completed_steps + ((scene_load_progress) if target_scene_path != "" else 0.0)
            >= api_steps
        )
        and ( not load_scene_requested or load_scene_complete)
    ):

        _loading = false
        await play_tween_animation("exit")
        if load_scene_requested:
            _change_scene()

var special_background_links = {
    "mansion": {
        "attic_left_room": "mansion", 
        "attic_middle_room": "mansion", 
        "attic_right_room": "mansion", 
        "floor1": "mansion", 
        "floor2": "mansion"
    }, 
    "shack": {
        "lower_basement": "shack_basement", 
        "upper_basement": "shack_basement", 
        "floor1": "shack", 
        "floor2": "shack"
    }
}

func set_background():
    var scene_path_split: Array
    if loading_battle_scene:
        scene_path_split = get_tree().current_scene.scene_file_path.split("/")
    else:
        scene_path_split = target_scene_path.split("/")

    var scene_name: String = ""

    if scene_path_split.size() >= 2:
        scene_name = scene_path_split[-1].replace(".tscn", "")
        var folder_name: String = scene_path_split[-2]

        if folder_name in special_background_links:
            if scene_name in special_background_links[folder_name]:
                scene_name = special_background_links[folder_name][scene_name]

    var special_bg_path: String = "res://assets/load_backgrounds/special/%s.webp" % [scene_name]

    var progress_bar_position: float = 50.0
    if ResourceLoader.exists(special_bg_path):
        progress_bar_position = 77.0
        %bg.texture = load(special_bg_path)
    else:
        %bg.texture = load("res://assets/load_backgrounds/%s.webp" % [randi_range(1, 5)])
    progress_bar.position.y = control.size.y * (progress_bar_position / 100.0) - progress_bar.size.y / 2.0

func start_loading(total_steps: int):
    if !loading_battle_scene:
        loading_started.emit()
    SoundManager.mute_bus("World", true)
    set_background()
    control.visible = true
    play_tween_animation("enter")
    SoundManager.fadeout_main()

    _loading = true
    loading_full = true
    api_steps = total_steps
    completed_steps = 0
    load_scene_requested = false
    load_scene_complete = false

    scene_load_progress = 0
    progress_bar.value = 0
    run_ms = 0.0


var _playing_enter_animation: bool = false
signal _enter_animation_finished

func play_tween_animation(anim_name: String) -> void :
    if _playing_enter_animation:
        await _enter_animation_finished
    match anim_name:
        "enter":
            _playing_enter_animation = true
            bg.visible = false
            $Control / ProgressBar.modulate.a = 0.0
            black.modulate.a = 0.0
            if black_fadein_needed or !Settings.get_setting("fx", true):
                await UiTweenAnimator.node_fadein_alpha(black, 0.2)
            else:
                black.modulate.a = 1.0


            Ui.kill_location_header()
            Ui.visible = not target_scene_path in ["res://scenes/battle/battle.tscn", "res://scenes/login/login.tscn"]
            UiTweenAnimator.node_fadein_alpha($Control / ProgressBar, 0.1)
            bg.visible = true
            await UiTweenAnimator.node_fadein_dark($Control / bg, 0.15)
            _enter_animation_finished.emit()
            _playing_enter_animation = false
        "exit":
            if loading_battle_scene:
                while run_ms < 0.5:
                    await Utils.sleep(0.1)
            UiTweenAnimator.node_fadeout_alpha($Control / ProgressBar, 0.1)
            await UiTweenAnimator.node_fadeout_dark($Control / bg, 0.15)
            bg.visible = false

    await Utils.sleep(0.05)

func add_scene_to_load_additional(scene_path: String):
    target_scene_path = scene_path
    load_scene_requested = true
    if not get_instant_load():
        ResourceLoader.load_threaded_request(scene_path, "", false, ResourceLoader.CACHE_MODE_REUSE)
    _start_scene_loading_monitor()

func add_scene_to_load(scene_path: String, total_steps: int = 1, _black_fadein_needed: bool = true):
    if loading_full:
        await scene_loaded
    black_fadein_needed = _black_fadein_needed
    target_scene_path = scene_path
    loading_battle_scene = scene_path == "res://scenes/battle/battle.tscn"
    if not _loading:
        start_loading(total_steps)
    else:
        printerr("Loading - ", scene_loaded, " couldnt start")
    load_scene_requested = true
    if not get_instant_load():
        ResourceLoader.load_threaded_request(scene_path, "", false, ResourceLoader.CACHE_MODE_REUSE)
    _start_scene_loading_monitor()


func api_step_completed():
    if not _loading:
        return
    completed_steps += 1

func get_instant_load() -> bool:
    return INSTANT_LOAD and ("res://scenes/world/locations/scenes/" in target_scene_path)

func _start_scene_loading_monitor():
    if get_instant_load():
        load_scene_complete = true
        scene_load_progress = 1.0
    await get_tree().process_frame
    var progress: Array[float] = []
    while (
        ResourceLoader.load_threaded_get_status(target_scene_path, progress)
        == ResourceLoader.THREAD_LOAD_IN_PROGRESS
    ):
        scene_load_progress = progress[0]
        await get_tree().process_frame

    if (
        ResourceLoader.load_threaded_get_status(target_scene_path)
        == ResourceLoader.THREAD_LOAD_LOADED
    ):
        load_scene_complete = true
        scene_load_progress = 1.0
    elif (
        ResourceLoader.load_threaded_get_status(target_scene_path)
        == ResourceLoader.THREAD_LOAD_FAILED
    ):
        printerr("failed to load", target_scene_path)
        load_scene_complete = false
        scene_load_progress = 1.0


func calculate_progress() -> float:
    var completed: float = (
        completed_steps + (scene_load_progress if target_scene_path != "" else 0.0)
    )
    var api_progress = completed / float(api_steps) if api_steps > 0 else 0.0
    return clamp(api_progress * 100, 0, 100)

func kill():
    await play_tween_animation("exit")
    await UiTweenAnimator.node_fadeout_alpha(black)
    reset()

func _change_scene():
    if target_scene_path:
        if get_instant_load():
            get_tree().change_scene_to_packed(load(target_scene_path))
        else:
            if target_scene_path == "res://scenes/battle/battle.tscn":
                UiManager.battle_scene = ResourceLoader.load_threaded_get(target_scene_path).instantiate()
                get_tree().get_root().add_child(UiManager.battle_scene)
            else:
                get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(target_scene_path))
    if get_tree().current_scene == null:
        await Utils.sleep(0.2)
        while get_tree().current_scene == null:
            await get_tree().process_frame


    await UiTweenAnimator.node_fadeout_alpha(black)
    reset()
    scene_loaded.emit()

func reset():
    target_scene_path = ""
    black_fadein_needed = true
    control.visible = false
    loading_full = false
