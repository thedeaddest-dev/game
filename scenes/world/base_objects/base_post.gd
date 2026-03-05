extends Area2D

func _ready():
    if Server.Player.boss_achievements.has("%s_elementum" % self.name):
        %element.visible = true
