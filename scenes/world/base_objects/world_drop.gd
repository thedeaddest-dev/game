extends Node2D

@onready var sprite: Sprite2D = $sprite
@onready var capture_click: TextureButton = $sprite / capture_click

const GRAVITY: float = -1.6
const FRICTION: float = 0.8
const CUTOFF: float = 0.1

var life: float = 60
var dx: float = 0.0
var dy: float = 0.0
var stopped: bool = true
var collected: bool = false

var jump_offset: float = 12.0
var jump_velocity: float = 12.0
var start_jump: float = 12.0

var drop: Dictionary

func _on_capture_click_pressed() -> void :
    if collected:
        return
    collect()

func _on_capture_click_mouse_entered() -> void :
    if collected:
        return
    UiManager.spawn_tooltip(tr("GCLICK_TO_COLLECT"))

func _on_capture_click_mouse_exited() -> void :
    if collected:
        return
    UiManager.delete_tooltip()

func _exit_tree() -> void :

    if not is_instance_valid(WorldManager.player) or not is_instance_valid(Server.Player):
        return
    match drop.currency:
        "gold":
            WorldManager.player.animate_text("+" + ctr.display_currency_amount_tooltip("gold", drop.amount))
            Server.Player.set_prop("gold", Server.Player.gold + drop.amount)
        "event":
            WorldManager.player.animate_text("%+d %s" % [drop.amount, Server.EVENT_CURRENCY])
            Server.Player.set_prop("event", Server.Player.event + drop.amount)
        "potion":
            WorldManager.player.animate_text("+1 %s" % ctr.get_potion_name(drop.potion.name))
            var potion = Potion.new(drop.potion)
            Server.Player.update_inventory("potions", potion, 1)


func setup(_drop: Dictionary, ) -> void :
    self.drop = _drop

    var speed: int = 3 + int(randf() * 2)
    var angle: float = randf() * TAU

    self.dx = cos(angle) * speed
    self.dy = sin(angle) * speed
    self.stopped = false


    sprite.texture = load("res://assets/scenes/world/loot_drop/%s.png" % drop.currency)


    SoundManager.play_once("ui/loot_pop")


func _process(delta: float) -> void :
    if collected:
        return

    life -= delta
    if life <= 0:
        collected = true
        queue_free()
        return

    if stopped:
        return

    global_position += Vector2(dx, dy) * delta * 60
    jump_offset += jump_velocity * delta * 60
    jump_velocity += GRAVITY * delta * 60
    if jump_offset < 0:
        jump_offset = 0
        start_jump /= 2.0
        jump_velocity = start_jump

    if is_equal_approx(jump_offset, 0.0):
        dx *= FRICTION
        dy *= FRICTION
        if abs(dx) < CUTOFF and abs(dy) < CUTOFF:
            stopped = true

    sprite.position.y = - jump_offset

func collect() -> void :
    SoundManager.play_once("ui/loot_%s" % drop.currency)
    collected = true
    UiManager.delete_tooltip()

    var tween = create_tween()
    tween.tween_property(self, "global_position", WorldManager.player.position, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(sprite, "position:y", -80.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(sprite, "position:y", -40.0, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE).set_delay(0.2)

    await tween.finished
    queue_free()
