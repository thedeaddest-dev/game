extends TextureRect
class_name PartyMiscrit

var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)

@export var disable_train: bool = false


func _ready():
    connect("mouse_entered", _on_mouse_entered)
    connect("mouse_exited", _on_mouse_exited)


func update(_miscrit: Variant, _index: int):
    %index.text = str(_index)
    %image.texture = null
    %image.position = Vector2i(19, 13.5)
    %image.z_index = 0
    %team_container.disable_train = disable_train
    if not _miscrit:
        %image.visible = false
        %team_container.visible = false
        %add_label.visible = true
    else:
        %image.visible = true
        %add_label.visible = false
        %team_container.visible = true
        %team_container.update(_miscrit)
        HttpService.load_miscrit(
            %image, "texture", _miscrit.metadata, _miscrit.get_evo(), "miscrits"
        )


func _on_mouse_entered() -> void :
    %image.modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    %image.modulate = Color(1, 1, 1)
