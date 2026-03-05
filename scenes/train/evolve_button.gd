extends DefaultTextureButton

@onready var evolve_tooltip: TrainTooltip = %evolve_tooltip

func _on_mouse_entered():
    evolve_tooltip.visible = true
    super._on_mouse_entered()

func _on_mouse_exited():
    evolve_tooltip.visible = false
    super._on_mouse_exited()
