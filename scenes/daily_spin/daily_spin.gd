extends PopupMain
class_name DailySpin

@onready var rewards: Array = %rewards.get_children()

var is_spinning = false
var current_highlight_index = -1
var spin_delay = 0.04
var spin_time = 0
var final_index = -1
const SPIN_DURATION = 4.0
const MAX_SPIN_DELAY = 0.5
const TIMEOUT_DURATION = 10.0

var day: int
var spin_rewards: Array
var reward_metadata: Dictionary
var spinned: bool = false:
    set(value):
        spinned = value

        %spin.text = tr("UDAILY_SPIN_SPIN") if !value else ""
        %spin_again.visible = value

func _ready() -> void :
    super._ready()
    var res = await Server.rpc_call("get_daily_spin", {}, true)
    if not res["success"]:
        await Main.show_popup(tr("UDAILY_SPIN_RETREIVE_ERROR"))
    else:
        spinned = res["data"]["spinned"]
        day = res["data"]["day"]
        spin_rewards = res["data"]["rewards"]
        spin_rewards.shuffle()
        for i in range(9):
            %rewards.get_child(i).setup(spin_rewards[i])
        %rewards.visible = true
        %progress.visible = false
        %spin.visible = true

func start_spin():
    if is_spinning:
        return

    if spinned and Server.Player.platinum < 3:
        await Main.show_popup(tr("UDAILY_SPIN_NOT_ENOUGH_PLAT_ERROR"))
        return

    %spin.visible = false

    UiManager.block_all_inputs("spin")
    is_spinning = true
    spin_time = 0
    spin_delay = 0.04
    current_highlight_index = -1
    final_index = -1
    reward_metadata = {}

    var timeout_timer = get_tree().create_timer(TIMEOUT_DURATION)
    timeout_timer.timeout.connect(_handle_timeout)

    spin_tick()

    var res = await Server.rpc_call("run_daily_spin", {"day": day}, true)

    if timeout_timer.time_left > 0:
        timeout_timer.timeout.disconnect(_handle_timeout)

    if not res["success"]:
        %spin.visible = true
        UiManager.release_inputs_block("spin")
        await Main.show_popup(tr("UDAILY_SPIN_ATTEMPT_ERROR"))
        super._on_exit_pressed()
    else:
        if spinned:
            Server.Player.set_prop("platinum", Server.Player.platinum - 3)

        var received = res["data"]["reward"]
        reward_metadata = received.get("metadata", {})
        var idx = 0
        for reward in spin_rewards:
            if reward["idx"] == received["idx"]:
                final_index = idx
                break
            idx += 1

func _handle_timeout():
    if is_spinning and final_index == -1:
        is_spinning = false
        UiManager.release_inputs_block("spin")
        Main.show_popup(tr("UDAILY_SPIN_TIMED_OUT_ERROR"))
        super._on_exit_pressed()

func spin_tick():
    if !is_spinning:
        return

    spin_time += spin_delay

    if spin_time >= SPIN_DURATION and final_index >= 0:
        finish_spin()
        return

    if spin_time >= SPIN_DURATION:
        spin_delay = MAX_SPIN_DELAY
    else:
        spin_delay = min(spin_delay * 1.05, MAX_SPIN_DELAY)

    if current_highlight_index >= 0:
        rewards[current_highlight_index].toggled = false

    var new_index = current_highlight_index
    while new_index == current_highlight_index:
        new_index = randi() % 9

    current_highlight_index = new_index
    rewards[current_highlight_index].toggled = true

    SoundManager.play_once("ui/roulette_blip")

    await get_tree().create_timer(spin_delay).timeout
    spin_tick()

func finish_spin():
    is_spinning = false

    if current_highlight_index >= 0:
        rewards[current_highlight_index].toggled = false

    current_highlight_index = final_index
    rewards[current_highlight_index].toggled = true

    SoundManager.play_once("ui/roulette_finish")
    rewards[current_highlight_index].flash()
    UiManager.release_inputs_block("spin")
    spinned = true

    await get_tree().create_timer(1).timeout
    var reward: SpinRewardPopup = load("res://scenes/daily_spin/spin_reward_popup.tscn").instantiate()
    reward.setup(spin_rewards[final_index], reward_metadata)
    reward.done.connect(_on_exit_pressed)
    reward.respin.connect(start_spin)
    UiManager.add_node_to_ui(reward)

func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_rates_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/daily_spin/drop_rates.tscn").instantiate())
