extends Control

func _ready() -> void :
    ui_zoom_scale_changed(Settings.ui_zoom_scale)
    Settings.ui_zoom_scale_changed.connect(ui_zoom_scale_changed)

func _on_item_rect_changed() -> void :
    self.pivot_offset.x = self.size.x / 2.0
    self.pivot_offset.y = self.size.y / 100.0 * 80.0

func ui_zoom_scale_changed(new_zoom_scale_value: float):

    var new_scale: float = 1.0 + ((0.65 - new_zoom_scale_value) / 2.5)
    self.scale = Vector2(new_scale, new_scale)
