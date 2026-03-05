class_name MiscritShop

var id: int
var miscrit: Miscrit
var cost: int
var cost_s: int
var cost_r: int
var currency: String
var desc: String
var mname: String
var special: bool


func _init(data: Dictionary) -> void :
    id = data["id"]
    cost = data["cost"]
    cost_s = data["cost_s"]
    cost_r = data["cost_r"]
    currency = data["currency"].to_lower()
    special = data["special"]
    miscrit = Server.MiscritDict[int(data["miscrit_id"])]

    var miscrit_description: String = miscrit.descriptions[0].replace("...", "~~~")
    if miscrit_description.length() < 125:
        desc = miscrit_description
    else:
        var periods = miscrit_description.split(".")
        var period = periods[0]
        var period_length = period.length()
        if period_length <= 125:
            if period_length <= 70 and periods.size() >= 2:
                if periods[1].length() + period_length + 2 < 125:
                    desc = period + ". " + periods[1]
                else:
                    desc = period
            else:
                desc = period
        else:
            var commas = miscrit_description.split(",")
            if period.count(",") == 0:
                desc = period
            elif period.count(",") == 1:
                desc = commas[0]
            else:
                desc = commas[0] + ", " + commas[1]
    if (desc.length() < 60 and miscrit_description.length() >= 80) or desc.length() >= 125:
        var space_split = miscrit_description.split(" ")
        desc = ""
        for word in space_split:
            if desc.length() + word.length() + 1 <= 120:
                desc += word + " "
            else:
                break
        desc = desc.rstrip(" ,~!;:")
        desc += "..."
    desc = desc.replace("~", ".")
    if desc and desc[-1] != ".":
        desc += "."
