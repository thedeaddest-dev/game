extends PopupMain
class_name Shop

var config: = {
	"Relics": {"tabs": 1, "display": display_relics, "gap": 15, "buy_tab": "GBUY_RELICS", "title": "URELICS_SHOP_HEADER"}, 
	"Item": {"tabs": 2, "display": display_potions, "gap": 30, "buy_tab": "GBUY_ITEMS", "sell_tab": "GSELL_ITEMS", "title": "UITEM_SHOP_HEADER"}, 
	"Miscrit": {"tabs": 1, "display": display_miscrits, "gap": 15, "buy_tab": "GBUY_MISCRITS", "title": "UMISCRIT_SHOP_HEADER"}
}

@onready var title_node: NinePatchRect = %title

@onready var left = %left
@onready var right = %right
@onready var grid = %items
@export var type: String

var tab = "buy"
var curr_items = []
var inventory = []

var page: int = 0:
	set(value):
		page = value
		set_changer_opacity()

var max_pages: int = 0:
	set(value):
		max_pages = value
		set_changer_opacity()


func _ready():
	super._ready()
	for node in [ %left, %right]:
		node.pressed.connect(_on_changer_pressed.bind(node.name))
	for node in %currencies.get_children():
		node.login_ready()


func toggle_tabs():
	for node in %tabs.get_children():
		node.selected = node.name == tab
		if tab == "sell":
			if !Server.Player.inventory_updated.is_connected(setup_inventory_potions):
				Server.Player.inventory_updated.connect(setup_inventory_potions)
		else:
			if Server.Player.inventory_updated.is_connected(setup_inventory_potions):
				Server.Player.inventory_updated.disconnect(setup_inventory_potions)
		node.setup()

func update_tabs(state: bool):
	%tabs.get_child(0).mouse_filter = Control.MOUSE_FILTER_IGNORE if state else Control.MOUSE_FILTER_PASS
	%tabs.get_child(1).mouse_filter = Control.MOUSE_FILTER_IGNORE if state else Control.MOUSE_FILTER_PASS

func set_title_text(text: String):
	%title_text.text = config[type]["title"]
	await get_tree().process_frame
	title_node.size.x = %title_text.size.x + 42

func setup(_type: String, _tab: String = "buy"):
	type = _type
	tab = _tab

	update_tabs(true)
	set_title_text(config[type]["title"])
	%tabs.get_child(0).text = tr(config[type]["buy_tab"])
	%tabs.get_child(0).pressed.connect(load_type.bind(type, "buy"))
	%items.add_theme_constant_override("h_separation", config[type]["gap"])

	if config[type]["tabs"] == 2:
		%tabs.get_child(1).text = tr(config[type]["sell_tab"])
		%tabs.get_child(1).visible = true
		%tabs.get_child(1).pressed.connect(load_type.bind(type, "sell"))

	load_type(type, tab)


func load_type(_type: String, _tab: String = "buy"):
	page = 0
	tab = _tab
	%none.visible = false
	toggle_tabs()
	match _type:
		"Relics":
			await setup_relics()
		"Item":
			await Server.Player.load_inventory()
			if tab == "buy":
				await setup_potions()
			else:
				await setup_inventory_potions()
		"Miscrit":
			await setup_miscrits()
		_:
			pass

	update_tabs(false)


func set_changer_opacity():
	left.modulate.a = 1.0 if page >= 1.0 else 0.3
	right.modulate.a = 1.0 if page < max_pages - 1 else 0.3
	left.disabled = false if page >= 1 else true
	right.disabled = false if page < max_pages - 1 else true


func _on_changer_pressed(direction: String):
	if direction == "left" and page >= 1:
		page -= 1
		config[type]["display"].call()
	elif direction == "right" and page < max_pages - 1:
		page += 1
		config[type]["display"].call()


func setup_relics():
	var items = await get_items("relics")
	if items.size() == 0:
		return
	for relic in items:
		curr_items.append(Relic.new(relic))
	curr_items.sort_custom( func(a: Relic, b: Relic):
		if a.level < b.level:
			return true
		elif a.level > b.level:
			return false
		else:
			return a.cost < b.cost
	)
	%progress.visible = false
	max_pages = ceili(curr_items.size() / 9.0)
	display_relics()


func setup_potions():
	if curr_items.size() == 0:
		var items = await get_items("potions")
		if items.size() == 0:
			return
		for potion in items:
			curr_items.append(Potion.new(potion))
		%progress.visible = false
	max_pages = ceili(curr_items.size() / 9.0)
	display_potions()


func setup_inventory_potions():
	inventory = Server.Player.potions.filter( func(pot: Potion): return pot.sellable)
	%progress.visible = false
	if inventory.size() == 0:
		clear_items()
		%none.visible = true
		return
	max_pages = ceili(inventory.size() / 9.0)
	display_potions()


func setup_miscrits():
	var items = await get_items("miscrit_shop")
	if items.size() == 0:
		return
	items = Utils.sort_shop(items)
	for miscrit in items:
		curr_items.append(MiscritShop.new(miscrit))
	%progress.visible = false
	max_pages = ceili(curr_items.size() / 9.0)
	display_miscrits()


func display_relics():
	clear_items()
	for relic in curr_items.slice(page * 9, (page + 1) * 9):
		var relic_panel: ShopRelic = load("res://scenes/shop/shop_relic.tscn").instantiate()
		grid.add_child(relic_panel)
		relic_panel.setup(relic)


func display_potions():
	clear_items()
	var items = curr_items if tab == "buy" else inventory
	for potion in items.slice(page * 9, (page + 1) * 9):
		var potion_panel: ShopPotion = load("res://scenes/shop/shop_potion.tscn").instantiate()
		grid.add_child(potion_panel)
		potion_panel.setup(potion, tab == "sell")


func display_miscrits():
	clear_items()
	for miscrit in curr_items.slice(page * 9, (page + 1) * 9):
		var miscrit_panel: ShopMiscrit = load("res://scenes/shop/shop_miscrit.tscn").instantiate()
		grid.add_child(miscrit_panel)
		miscrit_panel.setup(miscrit)


func get_items(_type) -> Array:
	var data = await DataService.request(_type)
	if not data:
		Main.show_popup("Failed to fetch %s" % _type)
		return []
	return data


func clear_items():
	for item in grid.get_children():
		item.queue_free()
