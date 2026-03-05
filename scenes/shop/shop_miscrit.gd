extends Control
class_name ShopMiscrit

var miscrit: MiscritShop
var stats: String = ""


func setup(_miscrit: MiscritShop):
	miscrit = _miscrit
	%name.text = miscrit.miscrit.get_display_name(0)
	%image.texture = null
	HttpService.load_miscrit( %image, "texture", miscrit.miscrit, 0, "avatars")

	%normal.visible = false if miscrit.special else true
	%titlebg.visible = false if miscrit.special else true
	%miscritbg.visible = false if miscrit.special else true

	%special.visible = true if miscrit.special else false
	%specialbg.visible = true if miscrit.special else false
	%specialmiscritbg.visible = true if miscrit.special else false

	%description.add_theme_color_override("font_color", Color("#5D380D") if miscrit.special else Color("#414F62"))
	%name.add_theme_color_override("font_color", Color("#7E5A19") if miscrit.special else Color("#5c7a92"))

	%rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.miscrit.rarity)
	%element_icon.element = miscrit.miscrit.element
	%element_icon.update()
	%description.text = miscrit.desc

	%buy.setup(miscrit.currency, miscrit.cost)

	for stat in Constants.stat_keys:
		a = tr(Constants.stat_names[stat])
		b = tr(Constants.miscrit_stat_to_display_text[miscrit.miscrit.get(stat)])
		stats += (
			"    %s: %s    ‏\n" % [a, b]
		)
	stats = stats.rstrip("\n")


func _on_purchase():
	var confirm: ShopBuyMiscrit = load("res://scenes/shop/shop_buy_miscrit.tscn").instantiate()
	UiManager.add_node_to_ui(confirm)
	confirm.setup(miscrit)


func _on_info_mouse_entered() -> void :
	UiManager.spawn_tooltip(stats)


func _on_info_mouse_exited() -> void :
	UiManager.delete_tooltip()
