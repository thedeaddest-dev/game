extends DefaultButton
class_name TournamentTab

@export var tab: String

func _ready() -> void :
    super._ready()
    %name.text = tab

func toggle(curr: String):
    if curr == name:
        %NinePatchRect.texture = load("res://assets/scenes/tournament/TabButtonActive.png")
        disable()
    else:
        %NinePatchRect.texture = load("res://assets/scenes/tournament/TabButtonDefault.png")
        enable()
