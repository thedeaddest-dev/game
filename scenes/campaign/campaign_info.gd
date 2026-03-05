extends PopupMain
class_name CampaignInfo

func setup(point_data, campaign_index: int, point_index: int, info: Dictionary):
    var level = info.last_completed + 1
    var completed = level > point_data["end"]

    if completed:
        %current_stage_label.text = tr("GCOMPLETED")
        %current_stage_label.add_theme_color_override("font_color", Color.GREEN * 0.6 + Color.WHITE * 0.4)
        %current_stage_label.add_theme_color_override("font_outline_color", Color.GREEN.darkened(0.7))
        %x_offset_container.position.x = 62

        %subpoints.visible = false
        %team.visible = false
        %opponent_team_label.visible = false
        %attempts_label.visible = false
        %battle_button.visible = false
    else:
        var sub_stage: int = level - point_data["start"]
        %current_stage_label.text = tr("UCAMPAIGN_CURRENT_STAGE") % [campaign_index + 1, point_index + 1, sub_stage + 1]

    if info.tries >= 10:
        %attempts_label.text = tr("UCAMPAIGN_NO_ATTEMPTS_LEFT")
    else:
        %attempts_label.text = tr("UCAMPAIGN_TODAYS_ATTEMPTS") % [10 - info.tries]
    %name_label.text = tr(point_data["name"])
    if info.tries == 10 or completed:
        %battle_button.disable()

    setup_rewards(info.reward)
    setup_team(info.miscrits)

    for sub_level in range(point_data["start"], point_data["end"] + 1):
        var sub_level_index = sub_level - point_data["start"]
        var sub_level_node = %subpoints.get_child(sub_level_index)
        sub_level_node.visible = true
        sub_level_node.get_node("lvl").text = "%s-%s-%s" % [campaign_index + 1, point_index + 1, sub_level_index + 1]
        sub_level_node.get_node("lvl").modulate.a = 1.0
        sub_level_node.get_node("lvl").add_theme_color_override("font_outline_color", Color.DARK_RED.darkened(0.5))
        if sub_level > level:
            sub_level_node.texture_normal = load("res://assets/scenes/campaign/BlockedBattle.png")
            sub_level_node.get_node("lvl").modulate.a = 0.7
            sub_level_node.get_node("lvl").add_theme_color_override("font_outline_color", Color.DIM_GRAY.darkened(0.5))

        elif sub_level == level:
            sub_level_node.texture_normal = load("res://assets/scenes/campaign/CommonBattle.png")

        elif sub_level == level - 1:
            sub_level_node.texture_normal = load("res://assets/scenes/campaign/DoneBattle.png")
            sub_level_node.get_node("lvl").modulate.a = 0.7
            sub_level_node.get_node("lvl").add_theme_color_override("font_outline_color", Color.DARK_GREEN.darkened(0.5))

        else:
            sub_level_node.visible = false

func setup_rewards(reward: Dictionary):
    %gold.text = "%d" % reward.gold
    %gems.text = "%d" % reward.gems
    %platinum.text = "%d" % reward.platinum

func setup_team(miscrits: Array):
    for i in range(4):
        if i > miscrits.size() - 1:
            %team.get_child(i).visible = false
        else:
            var player_miscrit = PlayerMiscrit.new(miscrits[i])
            %team.get_child(i).setup(player_miscrit)

func _on_battle_button_pressed() -> void :
    if Server.Player.all_miscrits_dead():
        Main.show_popup(tr("GHEAL_YOUR_MISCRITS_FIRST"))
        return

    %battle_button.disable()
    var res = await Server.create_campaign_battle()
    if not res or not res["success"]:
        if res.get("data", null) and res.data.get("disabled", false):
            Main.show_popup(tr("GSERVER_UNDER_MAINTENANCE"))
        else:
            Main.show_popup(tr("GFAILED_TO_ENTER_BATTLE"))
        %battle_button.enable()
    else:
        UiManager.spawn_battle(res["data"]["matchId"])
        super._on_exit_pressed()
