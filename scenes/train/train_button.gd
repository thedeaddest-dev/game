extends DefaultTextureButton

@onready var train_tooltip: TrainTooltip = %train_tooltip

func _on_mouse_entered():
    train_tooltip.visible = true
    super._on_mouse_entered()

func _on_mouse_exited():
    train_tooltip.visible = false
    super._on_mouse_exited()
