extends TextureRect
class_name VirtuePanel

@onready var progress: TextureProgressBar = $progress
@onready var value: Label = $progress / value
@onready var more: TextureRect = $more_virtue
@onready var more_label: Label = $more_virtue / label
@onready var countdown: Timer = $countdown
@onready var heal: Button = $heal_now
@onready var animation_player: AnimationPlayer = %animation

var virtue_pool: int = 100
var has_heal_now: bool = false

func login_ready() -> void :
    Server.Player.changed.connect(update_state)
    Server.Player.trait_unlocked.connect(update_virtue_traits)
    update_virtue_traits()

func update_virtue_traits():
    virtue_pool = 100
    if Server.Player.right_traits.has(300):
        virtue_pool = 200
    has_heal_now = Server.Player.right_traits.has(10)
    %progress.max_value = virtue_pool
    Server.Player.virtue = min(virtue_pool, Server.Player.virtue)
    check_active_team()
    setup(Server.Player.virtue)

func check_active_team():
    for id in Server.Player.team:
        if Server.Player.miscrits[id].chp < Server.Player.miscrits[id].stats.hp:
            update_heal_visible(true)
            more.position.x = 5 if has_heal_now else 47
            return
    more.position.x = 47
    update_heal_visible(false)


func update_heal_visible(state: bool) -> void :
    if not has_heal_now:
        animation_player.play_backwards("heal_now_enter")
        heal.visible = false
        return
    if heal.visible == state:
        return
    heal.visible = state
    if state:
        animation_player.play("heal_now_enter")
    else:
        animation_player.play_backwards("heal_now_enter")


func update_state(type: String, _value: Variant):
    if type == "virtue":
        setup(_value)
    elif type == "team":
        check_active_team()


func setup(new_value: int):
    progress.value = new_value
    value.text = "%s/%s" % [new_value, virtue_pool]
    if int(new_value) != virtue_pool and countdown.is_stopped():
        countdown.start(1)


func _on_countdown_timeout() -> void :
    if not Server.Player:
        return
    if Server.Player.virtue >= virtue_pool:
        more.visible = false
        countdown.stop()
        return
    var since = int(Time.get_unix_time_from_system()) - Server.Player.last_heal
    var seconds = 180 - since % 180
    if seconds == 180:
        Server.Player.set_prop("virtue", Server.Player.virtue + 1)
    more_label.text = tr("UMAINUI_MORE_VIRTUE_IN") % [seconds / 60, seconds % 60]
    if !more.visible:
        more.visible = true


func _on_buy_more_mouse_entered() -> void :
    UiManager.spawn_tooltip("Heal with Platinum")


func _on_buy_more_mouse_exited() -> void :
    UiManager.delete_tooltip()


func _on_heal_now_pressed() -> void :
    if Server.Player.virtue < 10:
        await Main.show_popup(tr("UMAINUI_NOT_ENOUGH_VIRTUEERROR"))
    else:
        await (
            Main
            .show_popup(
                tr("UMAINUI_HEALNOW_CONFIRMATION"), 
                tr("GCONFIRM"), 
                tr("GYES"), 
                true, 
                tr("GNO"), 
                func(): await Server.heal(true), 
                func(): return
            )
        )


func _on_buy_more_pressed() -> void :
    Main.show_popup(
        tr("UARENA_HEAL_MISCRITS_FOR_5_PLAT"), 
        tr("GCONFIRMATION"), 
        tr("GYES"), 
        true, 
        null, 
        instant_heal
    )

func instant_heal():
    if await Server.instant_heal():
        Main.show_popup(tr("GYOUR_MISCRITS_HAVE_BEEN_HEALED"), tr("GSUCCESS"))
