extends Control
class_name InventoryRelic

@export var training: bool = false

var relic: Relic

func setup(_relic: Relic):
    relic = _relic
    %name.text = relic.get_display_name()
    %name.update()
    %description.text = relic.get_display_desc()
    %level.texture = load("res://assets/scenes/common/level%s.png" % relic.level)
    %relic.setup(false, relic)
    %count.text = str(relic.quantity)


func _on_effects_mouse_entered() -> void :
    UiManager.spawn_tooltip(relic.effects)


func _on_effects_mouse_exited() -> void :
    UiManager.delete_tooltip()
