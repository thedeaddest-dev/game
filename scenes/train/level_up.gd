extends PopupMain
class_name LevelUp

var from: int
var from_evo: int
var level_tween: Tween
var miscrit: PlayerMiscrit
var animation_running: = true

signal continue_btn


func common_setup():
    %message._update_font_size()
    %bgimage.texture = miscrit.metadata.get_bg()
    %miscrit.texture = null

    %miscrit.setup(miscrit, from / 10.0)
    %LevelProgress.setup(miscrit, from)

    %capture.visible = true
    SoundManager.play_loop("ui/train_numbers", 2.5)


func setup(_miscrit: PlayerMiscrit, diff: Dictionary, _from: int):
    from = _from
    miscrit = _miscrit
    from_evo = from / 10.0
    var levels = miscrit.level - from
    if levels > 1:
        %bonus_amount.text = tr("UTRAIN_LEVEL_UP_ADD_BONUS_STATS") % [levels, levels]
    else:
        %bonus_amount.text = tr("UTRAIN_LEVEL_UP_ADD_BONUS_STAT") % [1, 1]
    %message.text = tr("UTRAIN_LEVEL_UP_MISCRIT_IS_NOW_LEVEL") % [miscrit.get_name(from_evo), miscrit.level]

    %bonus.pressed.connect(_on_bonus_pressed)
    %continue.pressed.connect(_on_continue_pressed)

    common_setup()
    %LevelStatsPanel.setup(miscrit.stats, diff, levels)

    level_tween = create_tween()
    level_tween.tween_callback(release_ui).set_delay(3)
    level_tween.finished.connect( func(): animation_running = false)


func setup_rebonus(_miscrit: PlayerMiscrit, bonuses: Dictionary):
    from = 35
    miscrit = _miscrit
    %message.text = tr("UTRAIN_LEVEL_UP_REBONUS_MESSAGE") % miscrit.get_name(3)
    %title_text.text = tr("UTRAIN_LEVEL_UP_REBONUS_HEADER")
    %LevelProgress.visible = false
    %bonus.visible = false
    %keep.visible = true
    %continue.text = tr("GKEEPOLD")

    %keep.pressed.connect(confirm_rebonus.bind(true))
    %continue.pressed.connect(confirm_rebonus.bind(false))

    common_setup()
    %LevelStatsPanel.setup_rebonus(miscrit, bonuses)

    level_tween = create_tween()
    level_tween.tween_callback(release_ui).set_delay(3)
    level_tween.finished.connect( func(): animation_running = false)


func release_ui():
    %capture.visible = false


func confirm_rebonus(confirm: bool):
    UiManager.block_all_inputs("rebonus")
    if confirm:
        %keep.toggle_loading()
    else:
        %continue.toggle_loading()
    var res = await Server.rpc_call("confirm_rebonus", {"miscritId": miscrit.id, "confirm": confirm}, true)
    if not res["success"]:
        Main.show_popup(tr("UTRAIN_LEVEL_UP_FAILED_REBONUS_CONFIRM" if confirm else "UTRAIN_LEVEL_UP_FAILED_REBONUS_DISCARD"))
        if confirm:
            %keep.toggle_loading()
        else:
            %continue.toggle_loading()
    else:
        if confirm:
            miscrit.confirm_rebonus()
        miscrit.temp_rebonus = null
        _on_continue_pressed()
    UiManager.release_inputs_block("rebonus")


func _on_continue_pressed() -> void :
    Ui.finish_tutorial_step()
    super._on_exit_pressed()
    continue_btn.emit(from)

func _on_bonus_pressed():
    Ui.finish_tutorial_step()

    %bonus.toggle_loading()
    var amount = miscrit.level - miscrit.bonus_level
    if Server.Player.platinum < amount:
        %bonus.toggle_loading()
        return Main.show_popup(tr("UTRAIN_LEVEL_UP_ADDBONUS_NOTENOUGH_PLAT") % miscrit.get_name(from_evo))

    UiManager.block_all_inputs("bonus")
    var res = await Server.rpc_call("add_bonus", {"miscritId": miscrit.id, "currLevel": miscrit.level}, true)
    UiManager.release_inputs_block("bonus")
    if not res["success"]:
        Main.show_popup(tr("UTRAIN_LEVEL_UP_ADDBONUS_FAILED"))
        %bonus.toggle_loading()
    else:
        Server.Player.set_prop("platinum", Server.Player.platinum - (miscrit.level - miscrit.bonus_level))
        var diff = miscrit.add_bonus(res["data"])
        animation_running = true
        %capture.visible = true
        await %LevelStatsPanel.animate_bonus(diff)
        %bonus.visible = false
        animation_running = false
    %capture.visible = false


func skip_animations() -> void :
    if not animation_running:
        return

    animation_running = false
    if level_tween and level_tween.is_valid():
        level_tween.kill()

    %LevelStatsPanel.skip_to_final()

    SoundManager.stop_loop("ui/train_numbers")
    release_ui()

func _on_capture_pressed() -> void :
    skip_animations()
