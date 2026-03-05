extends Control

signal view_breakdown

var stats = {0: 0, 1: 0, 2: 0, 3: 0}


func _ready() -> void :
    %rank.text = str(Server.Player.level)
    %rank.update()

    for miscrit in Server.Miscrits:
        for i in range(4):
            stats[i] += 1 if miscrit.captured_evos[i] else 0


    %count1.text = "%d" % stats[0]
    %count2.text = "%d" % stats[1]
    %count3.text = "%d" % stats[2]
    %count4.text = "%d" % stats[3]


func _on_close_pressed() -> void :
    owner.on_close()


func _on_view_pressed() -> void :
    view_breakdown.emit()
