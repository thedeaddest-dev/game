extends Sprite2D
class_name Body

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var body_clothes: Sprite2D = $body_clothes
@onready var body: Sprite2D = self
@onready var hand_clothes: Sprite2D = $hand / hand_clothes
@onready var hand: Sprite2D = $hand
@onready var head: Sprite2D = $head
@onready var hair_sprite: Sprite2D = $hair
@onready var head_special: Sprite2D = $special
@onready var eye: Sprite2D = $head / eye

var gender: String

const HAND_POSITION_MAP = {"male": Vector2(0, 1), "female": Vector2(-1, 1)}
const HEAD_POSITION_MAP = {
    "male":
    {
        0: Vector2(-5, -62), 
        1: Vector2(-4, -58), 
        2: Vector2(-3, -61), 
        3: Vector2(-3, -62), 
        4: Vector2(-3, -60), 
        5: Vector2(-4, -58), 
        6: Vector2(-4, -60), 
        7: Vector2(-4, -61), 
        8: Vector2(-3, -59), 
        9: Vector2(-1, -63), 
        10: Vector2(0, -58), 
        11: Vector2(-1, -60), 
        12: Vector2(-1, -62), 
        13: Vector2(-1, -60), 
        14: Vector2(-1, -59), 
        15: Vector2(-1, -61), 
        16: Vector2(-1, -62), 
        17: Vector2(-1, -61)
    }, 
    "female":
    {
        0: Vector2(-2, -58), 
        1: Vector2(-2, -52), 
        2: Vector2(-2, -55), 
        3: Vector2(-1, -56), 
        4: Vector2(-2, -55), 
        5: Vector2(-2, -52), 
        6: Vector2(-2, -55), 
        7: Vector2(-1, -56), 
        8: Vector2(-1, -56), 
        9: Vector2(-1, -57), 
        10: Vector2(-1, -54), 
        11: Vector2(-1, -58), 
        12: Vector2(0, -59), 
        13: Vector2(-1, -56), 
        14: Vector2(-1, -54), 
        15: Vector2(-1, -57), 
        16: Vector2(0, -58), 
        17: Vector2(0, -56)
    }
}


func update_gender_visuals():
    hand.position = HAND_POSITION_MAP[gender]


func update_player_visual(config: Dictionary) -> void :
    gender = config["gender"]
    update_gender_visuals()
    _on_body_frame_changed()
    var outfit = config["outfit"]
    var hair = config["hair"]

    var clothes_texture = load("res://assets/scenes/world/player/%s/clothes/%s.png" % [gender, outfit])
    var hair_texture = load("res://assets/scenes/world/player/%s/hair/%s.png" % [gender, hair])
    body_clothes.texture = clothes_texture
    hand_clothes.texture = clothes_texture
    head.texture = load("res://assets/scenes/world/player/%s/head.png" % gender)
    body.texture = load("res://assets/scenes/world/player/%s/body.png" % gender)
    hand.texture = load("res://assets/scenes/world/player/%s/body.png" % gender)
    eye.texture = load("res://assets/scenes/world/player/%s/eye.png" % gender)

    var body_color = config["skin"]
    body.self_modulate = body_color
    hand.self_modulate = body_color
    head.self_modulate = body_color
    hair_sprite.texture = hair_texture
    head_special.texture = hair_texture
    if gender == "male":
        head_special.visible = "guard" in hair


func play(anim_name):
    animation_player.play(anim_name)


func _on_body_frame_changed() -> void :
    if not gender:
        return
    var head_pos = HEAD_POSITION_MAP[gender][self.frame]
    head.position = head_pos
    head_special.position = head_pos
    hair_sprite.position = head_pos


func _blink():
    eye.frame = 1
    await Utils.sleep(randf_range(0.05, 0.1))
    eye.frame = 0
    await Utils.sleep(randf_range(0.05, 0.1))


func _on_blinking_timer_timeout() -> void :
    %blinking_timer.wait_time = randf_range(0.5, 5)
    %blinking_timer.start()
    if randi_range(1, 2) == 2:
        _blink()
    else:
        await _blink()
        _blink()
