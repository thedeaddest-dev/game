extends Control
class_name LeaderboardPlayerCard


func setup(ranking: Dictionary):
    %name.text = ranking.username
    %name.update()

    HttpService.load_avatar( %avatar, Server.Player.user_id)
    %rankbg.visible = ranking.rank > 3
    %medal.visible = ranking.rank <= 3

    if ranking.rank <= 3:
        %medal.texture = load("res://assets/scenes/arenas/medal_%d.png" % ranking.rank)
    else:
        %rank.text = "%d" % ranking.rank
        %rank.update()

    %record.text = "%d-%d" % [ranking.metadata.wins, ranking.metadata.losses]
    %points.text = "%d" % ranking.points
