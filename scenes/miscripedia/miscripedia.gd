extends PopupMain
class_name Miscripedia

@onready var miscripedia: TextureRect = %popup
@onready var active_sort: TextureButton = %All

var train: bool = false


func disconnect_all_connections(node: TextureButton) -> void :
    for signals in node.pressed.get_connections():
        node.pressed.disconnect(signals["callable"])


func setup_miscripedia_changers():
    for node in [ %right, %left]:
        disconnect_all_connections(node)
        node.pressed.connect( %Miscripedia_pages.change_page.bind(node.name))
    %Miscripedia_pages.set_changer_opacity()


func setup_miscrit_changers():
    for node in [ %right, %left]:
        disconnect_all_connections(node)
        node.pressed.connect( %Miscrit_pages.change_page.bind(node.name))
        node.visible = true


func setup_quest_changers():
    for node in [ %right, %left]:
        disconnect_all_connections(node)
        node.pressed.connect( %Feats_pages.change_page.bind(node.name))


func setup_main_changers():
    for node in %main_changers.get_children():
        node.pressed.connect(change_to.bind(node.name))


func change_to(change_name: String):
    for pages in [ %Miscripedia_pages, %Miscrit_pages, %Feats_pages]:
        var method = "display" if change_name in pages.name else "hide"
        pages.call(method)

    match change_name:
        "Miscripedia":
            setup_miscripedia_changers()
        "Feats":
            setup_quest_changers()

    for node in %main_changers.get_children():
        node.disabled = false
    %main_changers.get_node(change_name).disabled = true


func setup_sort_buttons():
    for node in %Miscripedia_pages.sort_1.get_children() + %Miscripedia_pages.sort_2.get_children():
        node.pressed.connect(_on_filter_button_pressed.bind(node))


func get_filtered_miscrits() -> Array:
    var miscrits
    if active_sort.name == "All":
        miscrits = Server.Miscrits
    elif active_sort.name == "Dual":
        miscrits = Server.Miscrits.filter( func(miscrit): return miscrit.dual)
    else:
        miscrits = Server.Miscrits.filter( func(miscrit): return active_sort.name in miscrit.element)
    return miscrits


func _on_filter_button_pressed(button: TextureButton) -> void :
    if active_sort != null and active_sort != button:
        active_sort.button_pressed = false
    active_sort = button
    active_sort.button_pressed = true
    %Miscripedia_pages.page = 0
    %Miscripedia_pages.setup_main_page()


func _ready():
    setup_sort_buttons()
    %Miscripedia_pages.evo_clicked.connect(_on_evo_click)
    %Miscripedia_pages.display()
    setup_miscripedia_changers()
    setup_main_changers()
    %Miscrit_pages.hide()
    super._ready()


func _on_evo_click(miscrit: Miscrit, evo_id: int, _train: bool = false):
    train = _train
    %Miscripedia_pages.hide()
    %Miscrit_pages.display(miscrit, evo_id)
    if not train:
        setup_miscrit_changers()
    else:
        %left.visible = false
        %right.visible = false
        %main_changers.visible = false


func _on_evo_close():
    if train:
        _on_exit_pressed()
    else:
        %Miscripedia_pages.visible = true
        %Miscrit_pages.visible = false
        setup_miscripedia_changers()


func _on_exit_pressed() -> void :
    super._on_exit_pressed()
