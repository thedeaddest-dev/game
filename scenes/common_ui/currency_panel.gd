extends Control
class_name CurrencyPanel

@export var icon: CompressedTexture2D = null
@export var shop: bool = false
@export var store: bool = false

var tooltip_map = {
    "gold": "UMAINUI_MORE_GOLD", "gems": "UMAINUI_MORE_GEMS", "platinum": "UMAINUI_MORE_PLATINUM"
}


func _ready() -> void :
    if !icon:
        return
    %icon.texture = icon
    var _size = icon.get_size()
    %bg.visible = !shop
    %shopbg.visible = shop
    %icon.set_position(Vector2(18 - _size.x, 0))
    %add.visible = !store
    %icon.mouse_entered.connect(show_icon_tooltip)
    %icon.mouse_exited.connect(hide_icon_tooltip)
    %add.mouse_entered.connect(show_tooltip)
    %add.mouse_exited.connect(hide_tooltip)
    if self.name == "event":
        %value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        %value.position.x += 5
        %value.custom_minimum_size.x = 30
        await get_tree().process_frame
        %value.size.x = 55
        self.custom_minimum_size.x = 110
        self.size.x = 110
        %bg.custom_minimum_size.x = 110
        %bg.size.x = 110


func login_ready() -> void :
    update_state(self.name, Server.Player.get(self.name))
    Server.Player.changed.connect(update_state)


func update_state(type: String, value: Variant):
    if type != self.name:
        return
    if value > 10000000:
        %value.text = "%.2f M" % (ceil(value / 10000.0) / 100.0)
    else:
        %value.text = "%s" % int(value)


func show_tooltip():
    UiManager.spawn_tooltip(tr(tooltip_map[self.name]))


func hide_tooltip():
    UiManager.delete_tooltip()


func show_icon_tooltip():
    if self.name == "event":
        UiManager.spawn_tooltip(Server.EVENT_CURRENCY)
    else:
        UiManager.spawn_tooltip(ctr.get_currency_text(self.name))


func hide_icon_tooltip():
    UiManager.delete_tooltip()


func _on_add_pressed() -> void :
    UiManager.show_store(self.name)
