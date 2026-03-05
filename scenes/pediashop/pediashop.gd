extends PopupMain
class_name Pediashop

var miscrits: Array[MiscritShop] = []
var page: int = 0
var max_pages: int = 0

func _ready() -> void :
    super._ready()
    balance_update("gems", Server.Player.gems)
    Server.Player.changed.connect(balance_update)

    for node in [ %left, %right]:
        node.pressed.connect(change_page.bind(node.name))
        node.disabled = true

    setup_miscrits()

func balance_update(type: String, _value: Variant):
    if type != "gems":
        return
    %gems.text = "%s" % Server.Player.gems
    %gems.update()

func change_page(direction: String):
    if direction == "left":
        page -= 2
        if page < 0:
            page = ((miscrits.size() - 1) / 2) * 2
    elif direction == "right":
        if page + 2 >= miscrits.size():
            page = 0
        else:
            page += 2

    display_miscrits()

func setup_miscrits():
    var shop = await get_miscrits("miscrit_shop")
    if shop.size() == 0:
        return
    %progress.visible = false
    shop = shop.filter( func(m): return m.special)
    for miscrit in shop:
        miscrits.append(MiscritShop.new(miscrit))
    miscrits = Utils.sort_shop_rarity(miscrits)
    %progress.visible = false
    max_pages = ceili(miscrits.size() / 2.0)
    display_miscrits()

func display_miscrits():
    %left.disabled = false
    %right.disabled = false

    %page1.setup(miscrits[page])
    if page + 1 < miscrits.size():
        %page2.visible = true
        %page2.setup(miscrits[page + 1])
    else:
        %page2.visible = false


func get_miscrits(_type: String) -> Array:
    var data = await DataService.request(_type)
    if not data:
        Main.show_popup("Failed to fetch %s" % _type)
        return []
    return data


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_balance_pressed() -> void :
    UiManager.show_store("gems")


func _on_balance_mouse_entered() -> void :
    %balance.modulate = Color(1.2, 1.2, 1.2)


func _on_balance_mouse_exited() -> void :
    %balance.modulate = Color(1.0, 1.0, 1.0)
