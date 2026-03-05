extends Control

@onready var page_1: VBoxContainer = $BoxContainer / page1 / MarginContainer / page_1
@onready var page_2: VBoxContainer = $BoxContainer / page2 / MarginContainer / page_2
@onready var sort_1: HBoxContainer = $BoxContainer / page1 / sort1
@onready var sort_2: HBoxContainer = $BoxContainer / page2 / sort2
@onready var right: TextureButton = $"../right"
@onready var left: TextureButton = $"../left"

signal evo_clicked(miscrit: Miscrit, evo_id: int)

var page: int = 0
var max_pages: int:
    set(value):
        max_pages = value
        set_changer_opacity()


func display() -> void :
    setup_main_page()
    visible = true


func set_changer_opacity():
    left.visible = true if page > 0 else false
    right.visible = true if page < max_pages - 1 else false


func change_page(direction):
    if direction == "right" and page < max_pages - 1:
        page += 1
        setup_main_page()
    elif direction == "left" and page != 0:
        page -= 1
        setup_main_page()


func setup_main_page() -> void :
    clear_pages()
    spawn_evolutions()
    pass


func spawn_evolutions():
    var miscrits = get_miscrits_to_display()
    var curr_page = page_1
    for i in miscrits.size():
        var page_index = i
        if i > 6:
            curr_page = page_2
            page_index -= 7
        var evolution_box = curr_page.get_child(page_index)
        evolution_box.evo_clicked.connect( func(evo_id): evo_clicked.emit(miscrits[i], evo_id))
        evolution_box.update(miscrits[i])


func get_miscrits_to_display(custom_page = null):
    var page_ = page if custom_page == null else custom_page
    var miscrits = owner.get_filtered_miscrits()
    max_pages = ceili(miscrits.size() / 14.0)
    return miscrits.slice(14 * page_, 14 * page_ + 14)


func clear_pages():
    for evolution_box in page_1.get_children() + page_2.get_children():
        evolution_box.visible = false
        for evo_click in evolution_box.evo_clicked.get_connections():
            evolution_box.evo_clicked.disconnect(evo_click["callable"])
            evolution_box.hide_all()


func _exit_tree():
    clear_pages()


func _on_close_pressed() -> void :
    owner._on_exit_pressed()
