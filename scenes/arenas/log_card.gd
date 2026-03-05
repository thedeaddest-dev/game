extends Control
class_name LogCard

var pfp = preload("res://assets/scenes/main_ui/siloption_2.png")

func setup(_log: Dictionary):
    %player1_name.text = _log.p1Name
    %player2_name.text = _log.p2Name

    %player1_points.text = "%+d" % _log.p1Points if _log.p1Points else ""
    %player2_points.text = "%+d" % _log.p2Points if _log.p2Points else ""

    %player1_avatar.texture = pfp
    %player2_avatar.texture = pfp

    for i in range(4):
        %player1_team.get_child(i).setup(_log.p1Team[i])
        %player2_team.get_child(i).setup(_log.p2Team[i])

    HttpService.load_avatar( %player1_avatar, _log.p1Id)
    HttpService.load_avatar( %player2_avatar, _log.p2Id)
