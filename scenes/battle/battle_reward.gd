extends Control
class_name BattleReward


func setup(type: String, value: Variant):
    match type:
        "gold":
            %name.text = ctr.get_currency_text(type)
            %gold.visible = true
            %gold_amount.text = "%d" % value
            Server.Player.set_prop("gold", Server.Player.gold + value)
        "gems":
            %name.text = ctr.get_currency_text(type)
            %gems.visible = true
            %gems_amount.text = "%d" % value
            Server.Player.set_prop("gems", Server.Player.gems + value)
        "platinum":
            %name.text = ctr.get_currency_text(type)
            %platinum.visible = true
            %plat_amount.text = "%d" % value
            Server.Player.set_prop("platinum", Server.Player.platinum + value)
        "essence":
            %name.visible = false
            %item.texture = load("res://assets/scenes/battle/essence/essence_of_%s.png" % value.to_lower())
            %item.visible = true
        "tPoints" when value != 0:
            %name.text = "Tournament"
            %tpoints.visible = true
            %tpoints_amount.text = "%+d" % value
        "points" when value != 0:
            %name.text = ctr.get_currency_text(type)
            %points.visible = true
            %points.text = "%+d" % value
        "event" when value != 0:
            %name.text = Server.EVENT_CURRENCY
            %event.visible = true
            %event_amount.text = "%d" % value
            Server.Player.set_prop("event", Server.Player.event + value)
