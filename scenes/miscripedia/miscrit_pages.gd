extends Control


@onready var header_name: LabelAutoSizer = $Header / Name
@onready var element_icon: TextureRect = $Header / element_icon_large
@onready var rarity: Label = $Header / Rarity
@onready var miscrit_image: TextureRect = $ImageContainer / Image
@onready var hp: MiscripedaStat = $StatsPanel / Stats / hp_spd / hp
@onready var spd: MiscripedaStat = $StatsPanel / Stats / hp_spd / spd
@onready var ea: MiscripedaStat = $StatsPanel / Stats / ea_ed / ea
@onready var ed: MiscripedaStat = $StatsPanel / Stats / ea_ed / ed
@onready var pa: MiscripedaStat = $StatsPanel / Stats / pa_pd / pa
@onready var pd: MiscripedaStat = $StatsPanel / Stats / pa_pd / pd


@onready var header2_name: LabelAutoSizer = $Header2 / Name
@onready var evo_num: Label = $Header2 / Evolution
@onready var element: Label = $"Info Panel/Element"
@onready var location: Label = $"Info Panel/Location"
@onready var desc: Label = $"Info Panel/Desc"
@onready var info_avatar: MiscripediaAvatar = $"Info Panel/info_avatar"

@onready var evos: VBoxContainer = $Evos
@onready var abilities: GridContainer = $AbilitiesPanel / Abilities
@onready var locations: Label = $"Info Panel/Location"

@onready var right: TextureButton = $"../right"
@onready var left: TextureButton = $"../left"

var evo_id: int
var miscrit: Miscrit


func change_page(direction: String):
    var miscrits: Array[Miscrit] = owner.get_filtered_miscrits()
    miscrits = miscrits.filter( func(m): return m.unlocked)
    if direction == "left":
        var new_miscrit_index = miscrits.find(miscrit)
        miscrit = miscrits[new_miscrit_index - 1]
    elif direction == "right":
        var new_miscrit_index = (miscrits.find(miscrit) + 1) % miscrits.size()
        miscrit = miscrits[new_miscrit_index]

    self.display(miscrit, 0)


func _ready():
    var evo: EvoPanel
    miscrit_image.draw.connect(_on_image_load)
    for i in range(4):
        evo = evos.get_child(i)
        evo.pressed.connect(_on_evo_click.bind(i))

    %Evolution.text = tr("UMISCRIPEDIA_EVOLUTION") % 4


func display(_miscrit: Miscrit, _evo_id: int):
    miscrit = _miscrit
    evo_id = _evo_id

    miscrit_image.texture = null
    element_icon.element = miscrit.element
    element_icon.update()

    header_name.set_text(miscrit.get_display_name(evo_id))
    header_name._check_line_count()
    rarity.add_theme_color_override("font_color", Utils.get_rarity_color(miscrit.rarity))
    rarity.text = tr(Constants.rarity_to_display_text[miscrit.rarity])

    HttpService.load_miscrit(miscrit_image, "texture", miscrit, evo_id, "miscrits")

    hp.update("hp", miscrit.hp)
    ea.update("ea", miscrit.ea)
    ed.update("ed", miscrit.ed)
    pa.update("pa", miscrit.pa)
    pd.update("pd", miscrit.pd)
    spd.update("spd", miscrit.spd)

    header2_name.set_text(miscrit.get_display_name(evo_id))
    header2_name._check_line_count()

    var found = ", ".join(miscrit.locations.keys())

    if found.contains("non"):
        locations.text = "???"
    elif found.contains("Shop"):
        locations.text = "Miscrit Shop"
    else:
        locations.text = found
        locations.update()

    evo_num.text = tr("UMISCRIPEDIA_EVOLUTION") % (evo_id + 1)
    info_avatar.texture_normal = null
    info_avatar.setup(miscrit, evo_id)
    desc.text = miscrit.get_display_desc(evo_id)

    element.text = Utils.slash_element(miscrit.element) + " Miscrit"
    update_evos()
    update_abilities()

    visible = true


func _on_image_load():
    if not miscrit_image.texture:
        return
    var _size = miscrit_image.texture.get_size()
    if _size.x > 284 or _size.y > 216:
        miscrit_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH
        miscrit_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        miscrit_image.size_flags_vertical = Control.SIZE_EXPAND_FILL
    else:
        miscrit_image.expand_mode = TextureRect.EXPAND_KEEP_SIZE
        miscrit_image.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
        miscrit_image.size_flags_vertical = Control.SIZE_SHRINK_END


func update_evos():
    var evo: EvoPanel
    for i in range(4):
        evo = evos.get_child(i)
        evo.setup(miscrit, i, evo_id)
        toggle_evo(evo, i)


func toggle_evo(evo: EvoPanel, _evo_id: int):
    evo.disabled = !miscrit.seen_evos[_evo_id]
    evo.mouse_default_cursor_shape = (
        Control.CURSOR_ARROW if evo.disabled else Control.CURSOR_POINTING_HAND
    )


func update_abilities():
    var ability: MiscripediaAbility
    for i in range(12):
        ability = abilities.get_child(i)
        var miscrit_ability = miscrit.abilities[i]
        var locked = miscrit_ability.level > (evo_id + 1) * 10 - 9
        ability.setup(miscrit_ability, locked)


func _on_evo_click(_evo_id: int):
    evo_id = _evo_id
    display(miscrit, _evo_id)


func _exit_tree():
    queue_free()


func _on_close_pressed() -> void :
    owner._on_evo_close()
