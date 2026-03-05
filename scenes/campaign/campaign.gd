extends PopupMain



var choosen_campaign = "forest"
var user_current_campaign: String = "forest"
var info: Dictionary
var level: int

func _ready() -> void :
    super._ready()
    load_campaign_info()
    Main.fade_exit_from_batle.connect(load_campaign_info.bind(true))

func load_campaign_info(force: bool = false):
    %popup.self_modulate = Color(0.0, 0.0, 0.0)
    %loader.visible = true
    %left.visible = false
    %right.visible = false
    %campaign_points.visible = false
    info = await Server.Player.load_campaign_info(force)
    if not info:
        Main.show_popup(tr("UCAMPAIGN_LOADERROR"))
        super._on_exit_pressed()
    else:
        level = info.last_completed + 1
        %loader.visible = false
        %popup.visible = true
        %left.visible = true
        %right.visible = true
        %campaign_points.visible = true
        %popup.self_modulate = Color(1, 1, 1)
        setup()

func setup():
    user_current_campaign = Utils.get_current_campaign(level)
    choosen_campaign = user_current_campaign
    setup_display()

func connect_press_signals(points_node: Control):
    for point in points_node.get_children():
            point.pressed.connect(open_campaign_info.bind(choosen_campaign, point.get_index()))

func open_campaign_info(campaign_name: String, point_index: int):
    var campaign_info_node = load("res://scenes/campaign/campaign_info.tscn").instantiate()
    UiManager.add_node_to_ui(campaign_info_node)
    var campaign_point_data: Dictionary = Constants.available_campaigns[campaign_name]["points"][point_index].duplicate(true)
    var campaign_index: int = Constants.campaigns_order.find(campaign_name)
    campaign_point_data["start"] = Utils.get_point_start(campaign_index, point_index)
    campaign_point_data["end"] = Utils.get_point_end(campaign_index, point_index)
    campaign_info_node.setup(
        campaign_point_data, 
        campaign_index, point_index, info
    )

func setup_display():
    %campaign_label.text = tr("UCAMPAIGN_CAMPAIGN") % [Constants.campaigns_order.find(choosen_campaign) + 1, Constants.campaigns.size()]
    %campaign_label.visible = true
    var required_level: int = Constants.available_campaigns[choosen_campaign]["min_level"]
    var level_requirement_satisfied: bool = Server.Player.level >= required_level
    %requirement_label.visible = !level_requirement_satisfied
    %requirement_label.text = tr("UCAMPAIGN_REQUIREMENT_LEVEL") % [required_level]

    if %campaign_points.get_child_count() > 0:
        %campaign_points.remove_child( %campaign_points.get_child(0))

    if Constants.campaign_reversed[user_current_campaign] < Constants.campaign_reversed[choosen_campaign] or !level_requirement_satisfied:
        %header_label.text = tr("UCAMPAIGN_LOCKED")
        %popup.self_modulate = Color(0.1, 0.1, 0.1)
    else:
        var points_node: Control = load("res://scenes/campaign/points/%s.tscn" % choosen_campaign).instantiate()
        %campaign_points.add_child(points_node)
        connect_press_signals(points_node)
        %header_label.text = Constants.available_campaigns[choosen_campaign]["name"]
        %popup.self_modulate = Color(1, 1, 1)

    %header_label.visible = true
    %popup.texture = load("res://assets/scenes/maps/%s.png" % [choosen_campaign])
    await get_tree().process_frame
    if %campaign_points.get_child_count() == 0:
        return

    var current_point_node = %campaign_points.get_child(0)

    var current_point_in_campaign = Utils.get_current_point(level)
    var previous_completed_campaign = Constants.campaigns_order.find(choosen_campaign) < Constants.campaigns_order.find(user_current_campaign)
    var everything_completed = level > Constants.CAMPAIGN_LAST_LEVEL

    for point in current_point_node.get_children():
        var point_index: int = point.get_index()

        if current_point_in_campaign > point_index or previous_completed_campaign or everything_completed:
            point.texture_normal = load("res://assets/scenes/campaign/DoneBattle.png")
        elif current_point_in_campaign == point_index:
            pass
        else:
            point.disabled = true
            point.texture_normal = load("res://assets/scenes/campaign/BlockedBattle.png")
    current_point_node.visible = true



func _on_right_pressed() -> void :
    if choosen_campaign == Constants.campaigns_order[-1]:
        choosen_campaign = Constants.campaigns_order[0]
    else:
        choosen_campaign = Constants.campaigns_order[Constants.campaigns_order.find(choosen_campaign) + 1]
    setup_display()

func _on_left_pressed() -> void :
    if choosen_campaign == Constants.campaigns_order[0]:
        choosen_campaign = Constants.campaigns_order[-1]
    else:
        choosen_campaign = Constants.campaigns_order[Constants.campaigns_order.find(choosen_campaign) - 1]
    setup_display()

func _on_button_pressed() -> void :
    level += 1
    setup()
    $bg / popup / Button / Label.text = str(level)


func _on_button_2_pressed() -> void :
    level -= 1
    setup()
