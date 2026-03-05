extends NinePatchRect
@onready var team_container: HBoxContainer = $team_container

var self_index: int
var available_team: Array[int] = []

signal delete_card(index)
signal new_name_applied(text)

func reset():
    self.visible = false
    _on_rename_exit()

func setup(card_name: String, index: int) -> void :
    if card_name == "default":
        %card_name.text = tr("UTEAMS_DEFAULT_NAME") % (index + 1)
    else:
        %card_name.text = card_name
    self_index = index

func setup_team(team: Array):
    available_team = []
    %select.visible = team.size() == 0
    team_container.visible = team.size() != 0
    team_container.get_children().map( func(child): child.visible = false)
    for index in team.size():
        var miscrit_id: int = team[index]
        if miscrit_id in Server.Player.miscrits:
            var miscrit: PlayerMiscrit = Server.Player.miscrits[miscrit_id]
            team_container.get_child(index).setup(miscrit)
            team_container.get_child(index).visible = true
            available_team.append(miscrit_id)

func _on_delete_pressed() -> void :
    delete_card.emit(self_index)

func _on_rename_pressed() -> void :
    %rename.visible = false
    %delete.visible = false
    %renaming.visible = true
    %input.text = %card_name.text

func _on_rename_exit():
    %rename.visible = true
    %delete.visible = true
    %renaming.visible = false


func _on_rename_accept_pressed() -> void :
    new_name_applied.emit( %input.text)
    _on_rename_exit()


func _on_input_text_submitted(new_text: String) -> void :
    new_name_applied.emit(new_text)
    _on_rename_exit()
