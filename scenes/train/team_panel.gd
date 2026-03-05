extends TextureRect
class_name TrainingTeamContainer

@onready var team_container: VBoxContainer = $team_container


func setup_team():
    for i in range(8):
        team_container.get_child(i).visible = false

    for i in range(4):
        if i > Server.Player.team.size() - 1:
            team_container.get_child(3 + i).visible = true
        else:
            var id = Server.Player.team[i]
            var miscrit_container: TrainingMiscritContainer = team_container.get_child(i)
            miscrit_container.update(Server.Player.miscrits[id])
            miscrit_container.visible = true
