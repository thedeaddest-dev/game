extends NinePatchRect
class_name TrainingStats

@export var bonuses: bool = false

@onready var container = $GridContainer
@onready var changer = %changer

@onready var stats = ["hp", "spd", "ea", "pa", "ed", "pd"]
@onready var colors = {1: Color.RED, 2: Color.WHITE, 3: Color.GREEN}

var miscrit: PlayerMiscrit


func _ready() -> void :
    for i in stats.size():
        var node: TextureRect = container.get_child(3 * i)
        node.mouse_entered.connect(_on_stat_entered.bind(node))
        node.mouse_exited.connect(_on_stat_exited.bind(node))


func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    changer.flip_h = !bonuses
    %label.text = tr("UTRAIN_STATS") if changer.flip_h else tr("UTRAIN_BONUS")
    set_stats(bonuses)


func set_stats(bonus: bool):
    container.columns = 2 if bonus else 3
    for i in stats.size():
        var key = ("%s_bonus" % stats[i]) if bonus else stats[i]
        var val = miscrit.get(key) if bonus else miscrit.stats[key]
        container.get_child(i * 3 + 1).text = str(val)
        var rating = miscrit.get(stats[i])
        container.get_child(i * 3 + 1).add_theme_color_override("font_color", colors[rating])
        container.get_child(i * 3 + 2).visible = !bonus
        container.get_child(i * 3 + 2).setup(rating)


func _on_changer_pressed() -> void :
    changer.flip_h = !changer.flip_h
    %label.text = tr("UTRAIN_STATS") if changer.flip_h else tr("UTRAIN_BONUS")
    set_stats( !changer.flip_h)
    UiManager.delete_tooltip()


func _on_stat_entered(node: TextureRect):
    if !changer.flip_h:
        return
    UiManager.spawn_tooltip(miscrit.stats_desc[node.name].rstrip("\n"))
    node.modulate = Color(1.2, 1.2, 1.2)


func _on_stat_exited(node: TextureRect):
    if !changer.flip_h:
        return
    UiManager.delete_tooltip()
    node.modulate = Color(1, 1, 1)


func _on_label_mouse_entered() -> void :
    UiManager.spawn_tooltip(tr("UTRAIN_CLICK_TO_VIEW_STATS" if !changer.flip_h else "UTRAIN_CLICK_TO_VIEW_BONUSES"))


func _on_label_mouse_exited() -> void :
    UiManager.delete_tooltip()
