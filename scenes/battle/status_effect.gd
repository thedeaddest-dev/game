extends TextureRect
class_name StatusEffect

var type: String
var value: Variant
var smaterial: ShaderMaterial
var maxed: bool = false

@onready var immune = %immune

const Immunities = {"CI": "Confuse", "SI": "Sleep", "PI": "Paralyze", "AI": "Antiheal"}


func _ready() -> void :
    smaterial = ShaderMaterial.new()
    smaterial.shader = preload("res://shaders/grayscale.gdshader")


func setup(_type: String, _value: Variant = null, _maxed: bool = false):
    type = _type
    maxed = _maxed
    if value == null:
        value = _value - 100 if type == "acc" else _value
    else:
        match type:
            "ea", "pa", "ed", "pd", "spd":
                value = _value
            "acc":
                value = _value - 100
            _:
                value = _value

    if type in Immunities.keys():
        texture = load("res://assets/scenes/battle/status/%s.png" % Immunities[type])
        self.material = smaterial
        immune.visible = true
    elif type == "Bot":
        texture = load("res://assets/scenes/battle/status/Bot_%s.png" % value.stat)
        self.material = null
        immune.visible = false
    else:
        texture = load("res://assets/scenes/battle/status/%s.png" % type)
        self.material = null
        immune.visible = false

    if value:
        update()


func update():
    if type == "Switch":
        return
    if value is int or value is float:
        %arrow_up.visible = value > 0
        %arrow_down.visible = value < 0
    elif value is Dictionary:
        if "turns" in value and value.get("turns", 0) > 0:
            %round.visible = true
            %round.text = "%d" % value["turns"]


func _on_mouse_entered() -> void :
    if Constants.stat_names.get(type, null) and not immune.visible:
        var message = "%s:  %+d" % [tr(Constants.stat_names[type]), value]
        if type == "acc":
            message += "%"
        if maxed:
            if value < 0:
                message += " " + tr("STATUS_EFFECT_CANT_LOWER_FURTHER")
            else:
                message += " " + tr("STATUS_EFFECT_CANT_RAISE_FURTHER")
        UiManager.spawn_tooltip(message)
    else:
        var message: String
        match value["type"]:
            "CI":
                message = tr("STATUS_EFFECT_CI") % value["turns"]
            "SI":
                message = tr("STATUS_EFFECT_SI") % value["turns"]
            "PI":
                message = tr("STATUS_EFFECT_PI") % value["turns"]
            "AI":
                message = tr("STATUS_EFFECT_AI") % value["turns"]
            "Negate":
                message = tr("STATUS_EFFECT_NEGATE")
            "Block":
                message = tr("STATUS_EFFECT_BLOCK") % value["ap"]
            "Barbed":
                message = tr("STATUS_EFFECT_BARBED") % value["turns"]
            "Switch":
                if value["turns"] < 3:
                    var switches_left: int = 3 - value["turns"]
                    if switches_left == 1:
                        message = tr("STATUS_EFFECT_SWITCH_WANRING_SINGULAR") % (switches_left)
                    else:
                        message = tr("STATUS_EFFECT_SWITCH_WANRING") % (switches_left)
                else:
                    message = tr("STATUS_EFFECT_SWITCH_PENALTY") % (15 + 5 * (value["turns"] - 3))
            "Poison":
                message = tr("STATUS_EFFECT_POISON") % [value["turns"], value["ap"]]
            "Disease":
                message = "DISEASE: %d rounds remaining until healed (%d AP)" % [value["turns"], value["ap"]]
            "Dot":
                message = tr("STATUS_EFFECT_%s_DOT" % value["element"].to_upper()) % [value["turns"], value["ap"]]
            "Bot":
                message = "%sBUFF OVER TIME: %d rounds remaining (%+d %s)" % ["DE" if value["ap"] < 0 else "", value["turns"], value["ap"], value["stat"].to_upper()]
            "Hot":
                message = tr("STATUS_EFFECT_HOT") % [value["turns"], value["ap"]]
            "SwitchCurse":
                message = tr("STATUS_EFFECT_SWITCHCURSE") % value["turns"]
            "Bleed":
                message = tr("STATUS_EFFECT_BLEED") % value["turns"]
            "Sleep":
                message = tr("STATUS_EFFECT_SLEEP") % value["turns"]
            "Confuse":
                message = tr("STATUS_EFFECT_CONFUSE") % value["turns"]
            "Paralyze":
                message = tr("STATUS_EFFECT_PARALYZE") % value["turns"]
            "Antiheal":
                message = tr("STATUS_EFFECT_ANTIHEAL") % value["turns"]
            "Ethereal":
                message = "ETHEREAL: %d rounds remaining (Impervious to True Damage)" % value["turns"]
            _:
                message = (
                    "%s: %d rounds remaining?"
                    %[value["type"].to_upper() + ".", value["turns"]]
                )

        if value.get("turns", null) == 1 and value["type"] != "Switch":
            message = message.replace("rounds", "round").replace("hits", "hit")
        UiManager.spawn_tooltip(message)
    modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    modulate = Color(1, 1, 1)
