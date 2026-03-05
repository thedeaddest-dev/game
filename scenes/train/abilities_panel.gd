extends TextureRect
class_name TrainingAbilities

@onready var abilities: GridContainer = $Abilities

@onready var left: TextureButton = $"../../ability_changers/left"
@onready var right: TextureButton = $"../../ability_changers/right"

var miscrit: PlayerMiscrit

var page = 0
var max_pages = 0

func set_changer_opacity():
    left.modulate.a = 1.0 if page > 0 else 0.3
    left.disabled = page == 0
    right.modulate.a = 1.0 if page < max_pages - 1 else 0.3
    right.disabled = page == max_pages - 1


func change_page(direction):
    if direction == "right" and page < max_pages - 1:
        page += 1
        show_page()
    elif direction == "left" and page != 0:
        page -= 1
        show_page()


func setup(_miscrit: PlayerMiscrit) -> void :
    page = 0
    max_pages = 0
    miscrit = _miscrit

    max_pages = ceil(miscrit.curr_abilities.size() / 4.0)
    show_page()


func show_page():
    set_changer_opacity()
    var curr_page: Array = miscrit.curr_abilities.slice(page * 4, page * 4 + 4)
    for i in range(4):
        var ability_button: AbilityButton = abilities.get_child(i)
        if i > curr_page.size() - 1:
            ability_button.visible = false
        else:
            ability_button.visible = true
            ability_button.enchanted = false
            ability_button.setup(curr_page[i], miscrit)
