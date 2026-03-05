extends PopupMain
class_name Inventory

var config: = {
    "relics": {"gap": 15, "display": display_relics}, 
    "potions": {"gap": 30, "display": display_potions}, 
    "packs": {"gap": 30, "display": display_potions}, 
    "others": {"gap": 30, "display": display_others}
}

@onready var left = %left
@onready var right = %right
@onready var grid = %items

var tab = "relics"
var curr_items = []

var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()

var max_pages: int = 0:
    set(value):
        max_pages = value
        set_changer_opacity()


func _ready():
    set_changer_opacity()
    super._ready()
    for node in [ %left, %right]:
        node.pressed.connect(_on_changer_pressed.bind(node.name))
    for node in %tabs.get_children():
        node.pressed.connect(_select_tab.bind(node.name))
    for node in %currencies.get_children():
        node.login_ready()
    await Server.Player.load_inventory()
    Server.Player.inventory_updated.connect( func(): _select_tab(tab))
    _select_tab("relics")
    %progress.visible = false


func toggle_tabs():
    for node in %tabs.get_children():
        node.selected = node.name == tab
        node.setup()


func set_changer_opacity():
    left.modulate.a = 1.0 if page >= 1.0 else 0.3
    right.modulate.a = 1.0 if page < max_pages - 1 else 0.3
    left.disabled = false if page >= 1 else true
    right.disabled = false if page < max_pages - 1 else true


func _select_tab(_tab: String):
    tab = _tab
    toggle_tabs()
    %items.add_theme_constant_override("h_separation", config[tab]["gap"])
    %items.add_theme_constant_override("v_separation", 40 if tab == "others" else 60)

    page = 0
    match tab:
        "relics":
            max_pages = ceili(Server.Player.relics.size() / 9.0)
            await display_relics()
        "potions":
            max_pages = ceili(Server.Player.potions.size() / 9.0)
            await display_potions()
        "packs":
            max_pages = ceili(Server.Player.packs.size() / 9.0)
            await display_packs()
        "others":
            max_pages = ceili(Server.Player.items.size() / 12.0)
            await display_others()
        _:
            pass


func _on_changer_pressed(direction: String):
    if direction == "left" and page >= 1:
        page -= 1
        config[tab]["display"].call()
    elif direction == "right" and page < max_pages - 1:
        page += 1
        config[tab]["display"].call()


func display_relics():
    clear_items()
    %none.visible = Server.Player.relics.size() == 0
    var curr = Server.Player.relics.slice(page * 9, (page + 1) * 9)
    for relic in curr:
        var relic_panel: InventoryRelic = load("res://scenes/inventory/inventory_relic.tscn").instantiate()
        grid.add_child(relic_panel)
        relic_panel.setup(relic)


func display_potions():
    clear_items()
    %none.visible = Server.Player.potions.size() == 0
    var curr = Server.Player.potions.slice(page * 9, (page + 1) * 9)
    for potion in curr:
        var potion_panel: InventoryPotion = load("res://scenes/inventory/inventory_potion.tscn").instantiate()
        grid.add_child(potion_panel)
        potion_panel.setup(potion)

func display_packs():
    clear_items()
    %none.visible = Server.Player.packs.size() == 0
    var curr = Server.Player.packs.slice(page * 9, (page + 1) * 9)
    for pack in curr:
        var pack_panel: InventoryPack = load("res://scenes/inventory/inventory_pack.tscn").instantiate()
        grid.add_child(pack_panel)
        pack_panel.setup(pack)

func display_others():
    clear_items()
    %none.visible = Server.Player.items.size() == 0
    var curr = Server.Player.items.slice(page * 12, (page + 1) * 12)
    for item in curr:
        var item_panel: InventoryItem = load("res://scenes/inventory/inventory_item.tscn").instantiate()
        grid.add_child(item_panel)
        item_panel.setup(item)

func clear_items():
    for item in grid.get_children():
        item.queue_free()


func _on_exit_pressed() -> void :
    super._on_exit_pressed()
