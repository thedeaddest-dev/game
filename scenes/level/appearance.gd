extends NinePatchRect
class_name Appearance

@onready var hair_panel = %hairs
@onready var skin_panel = %skins
@onready var outfit_panel = %outfits

signal on_avatar_updated(type: String, variant: Variant)

var max_pages = 0
var tab: String = "outfit"
var page: int = 0

@onready var config = Server.Player.avatar.duplicate()
@onready var panels = [ %outfits, %hairs, %skins]
@onready var tabs = [ %outfit, %hair, %skin]


func _ready():
    for _tab in %changers.get_children():
        _tab.pressed.connect(_on_changer_pressed.bind(_tab.name))
    for _tab in %categories.get_children():
        _tab.pressed.connect(_on_tab_pressed.bind(_tab.name))

    for panel in panels:
        for child in panel.get_children():
            child.panel_pressed.connect(_on_panel_pressed)

    setup()


func select_hair(type: String):
    for panel in panels[1].get_children():
        panel.select(panel.hair == type)


func select_outfit(type: String):
    for panel in panels[0].get_children():
        panel.select(panel.outfit_name == type)


func select_skin(type: Color):
    for panel in panels[2].get_children():
        panel.select(panel.color == type)


func _on_panel_pressed(type: String, variant: Variant):
    config[type] = variant

    match type:
        "skin":
            change_colors(variant)
            select_skin(variant)
        "hair":
            select_hair(variant)
        "outfit":
            select_outfit(variant)
        _:
            pass
    on_avatar_updated.emit(type, variant)


func change_colors(color: Color):
    for panel in panels:
        if panel.name == "skins":
            continue
        for child in panel.get_children():
            child.change_skin(color)


func _on_changer_pressed(direction: String):
    if direction == "left" and page > 0:
        page -= 1
        setup()
    elif direction == "right" and page < max_pages - 1:
        page += 1
        setup()


func _on_tab_pressed(tab_name: String):
    tab = tab_name
    page = 0

    for i in range(3):
        tabs[i].setup(tab_name == tabs[i].name)
        panels[i].visible = tab_name == tabs[i].name

    setup()


func set_changer_opacity():
    if tab == "skin":
        %changers.visible = false
        return
    %changers.visible = true
    %left.modulate.a = 0.5 if page == 0 else 1.0
    %left.disabled = page == 0
    %right.modulate.a = 0.5 if page == max_pages - 1 else 1.0
    %right.disabled = page == max_pages - 1


func setup(_config: Variant = null):
    if _config:
        config = _config.duplicate()

    match tab:
        "outfit":
            setup_outfits()
            select_outfit(config["outfit"])
        "hair":
            setup_hairs()
            select_hair(config["hair"])
        "skin":
            setup_skins()
            select_skin(config["skin"])


func setup_outfits():
    max_pages = Constants.outfits[config["gender"]].size() / 3
    set_changer_opacity()
    var curr = Constants.outfits[config["gender"]].slice(page * 3, (page + 1) * 3)
    for i in range(3):
        outfit_panel.get_child(i).setup(config["gender"], curr[i])


func setup_skins():
    set_changer_opacity()
    for i in Constants.skin_colors.size():
        skin_panel.get_child(i).setup(Constants.skin_colors[i], config["gender"])


func setup_hairs():
    max_pages = 4
    set_changer_opacity()
    var color = Constants.hair_colors[page]
    for i in range(6):
        hair_panel.get_child(i).setup(Constants.hairs[config["gender"]][color][i], config["gender"])


func _on_close_pressed() -> void :
    if config != Server.Player.avatar:
        (
            Main
            .show_popup(
                tr("ULEVEL_APPEARANCE_SAVE_MESSAGE"), 
                tr("ULEVEL_APPEARANCE_SAVE_CHANGES"), 
                tr("GYES"), 
                true, 
                tr("GNO"), 
                func(): return , 
                func(): owner.on_close()
            )
        )
        return
    owner.on_close()
