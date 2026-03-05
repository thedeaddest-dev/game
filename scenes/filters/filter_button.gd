extends DefaultButton
class_name FilterButton

signal on_toggle(on: bool)

func _on_toggled(_toggled_on: bool) -> void :
    if _toggled_on:
        %text.text = tr("UFILTERS_CLOSE_FILTERS")
    else:
        %text.text = tr("UFILTERS_FILTERS")
    on_toggle.emit(_toggled_on)

func set_count(count: int):
    %countbg.visible = count > 0
    %count.text = "%d" % count
