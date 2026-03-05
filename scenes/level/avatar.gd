extends NinePatchRect
class_name Avatar

signal on_gender_pressed(gender: String)
signal on_random_pressed
signal on_save_pressed

@onready var male: Button = %male
@onready var female: Button = %female

@onready var body: Sprite2D = %body
@onready var outfit: Sprite2D = %outfit
@onready var head: Sprite2D = %head
@onready var arm: Sprite2D = %arm
@onready var eyes: Sprite2D = %eyes
@onready var armoutfit: Sprite2D = %armoutfit
@onready var back_hair: Sprite2D = %backhair
@onready var front_hair: Sprite2D = %fronthair

@onready var config = Server.Player.avatar.duplicate()

signal on_randomized(config: Dictionary)


func enable_tutorial():
    %save.text = tr("ULEVEL_APPEARANCE_SAVE_CHANGES_TUTORIAL")


func _ready():
    male.pressed.connect(_gender_pressed.bind("male"))
    female.pressed.connect(_gender_pressed.bind("female"))
    for node in [male, female]:
        node.disabled = node.name == config["gender"]
        node.toggle()
    setup(config["gender"])


func get_random():
    var gender = config["gender"]
    config["outfit"] = Constants.outfits[gender].pick_random()
    var hair_color = Constants.hairs[gender].keys().pick_random()
    config["hair"] = Constants.hairs[gender][hair_color].pick_random()
    config["skin"] = Color(Constants.skin_colors.pick_random())


func set_skin_color():
    var color = Color(config["skin"])
    body.self_modulate = color
    arm.self_modulate = color
    head.self_modulate = color


func on_tab_change(tab: String):
    %genders.visible = tab == "appearance"
    %save.visible = tab == "appearance"
    self.custom_minimum_size.y = 332 if tab != "appearance" else 385
    self.size.y = 332 if tab != "appearance" else 385
    %bg.visible = tab == "appearance"
    %bg2.visible = tab != "appearance"


func setup(gender: String):
    if gender != config["gender"]:
        config["gender"] = gender
        get_random()
        on_randomized.emit(config)

    set_skin_color()
    var hair_texture = load(
        "res://assets/scenes/level/maker/%s/hair/%s.png" % [config["gender"], config["hair"]]
    )
    eyes.texture = load(
        "res://assets/scenes/level/%sBaseFaceMaker.png" % config["gender"].to_pascal_case()
    )
    head.texture = load(
        "res://assets/scenes/level/%sBaseHeadMaker.png" % config["gender"].to_pascal_case()
    )
    body.texture = load(
        "res://assets/scenes/level/%sBaseBodyMaker.png" % config["gender"].to_pascal_case()
    )
    arm.texture = load(
        "res://assets/scenes/level/%sBaseBodyMaker.png" % config["gender"].to_pascal_case()
    )

    outfit.texture = load(
        "res://assets/scenes/level/maker/%s/body/%s.png" % [config["gender"], config["outfit"]]
    )
    armoutfit.texture = load(
        "res://assets/scenes/level/maker/%s/body/%s.png" % [config["gender"], config["outfit"]]
    )

    back_hair.texture = hair_texture
    front_hair.texture = hair_texture
    back_hair.region_enabled = true
    front_hair.region_enabled = true

    back_hair.region_rect = Rect2(0, 0, hair_texture.get_width() / 2, hair_texture.get_height())
    front_hair.region_rect = Rect2(
        hair_texture.get_width() / 2, 0, hair_texture.get_width() / 2, hair_texture.get_height()
    )

    var hair_center: Vector2

    if config["gender"] == "female":
        hair_center = Vector2(
            93 + 2 - hair_texture.get_width() * 0.25, 38 - hair_texture.get_height() * 0.5
        )
        head.position = Vector2(81, 16)
        eyes.position = Vector2(81, 16)
    else:
        hair_center = Vector2(
            88 - hair_texture.get_width() * 0.25, 37 - hair_texture.get_height() * 0.5
        )
        head.position = Vector2(71, 16)
        eyes.position = Vector2(71, 16)

    back_hair.position = hair_center
    front_hair.position = hair_center


func _on_change(type: String, variant: Variant):
    config[type] = variant
    setup(config["gender"])


func _gender_pressed(gender: String):
    for node in [male, female]:
        node.disabled = node.name == gender
        node.toggle()
    on_gender_pressed.emit(gender)
    setup(gender)


func _on_random_pressed() -> void :
    get_random()
    setup(config["gender"])
    on_randomized.emit(config)


func _on_save_pressed() -> void :
    UiManager.block_all_inputs("avatar")
    %save.toggle_loading()
    var res = await Server.rpc_call(
        "update_avatar", 
        {
            "outfit": config["outfit"], 
            "hair": config["hair"], 
            "gender": config["gender"], 
            "skin": config["skin"].to_html()
        }
    )
    if res["success"]:
        Server.Player.update_avatar(config.duplicate())
        on_save_pressed.emit()
    else:
        Main.show_popup(tr("USETTINGS_SAVE_AVATAR_ERROR"))
    UiManager.release_inputs_block("avatar")
    %save.toggle_loading()
