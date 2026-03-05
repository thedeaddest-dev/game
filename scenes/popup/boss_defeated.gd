extends PopupMain
class_name BossDefeated


func setup(_notif: NakamaAPI.ApiNotification, data: Dictionary):
    SoundManager.fade_change_music("battles/elementum_essence")
    var achievement = Achievement.new(data)
    Server.Player.update_balance()

    var boss_name: String = achievement.metadata

    %name.text = tr("UBOSS_DEFEATED_NAME_" + boss_name)
    %name.update()
    %message.text = tr("UBOSS_DEFEATED_MESSAGE_" + boss_name)
    HttpService.load_texture( %boss_image, "texture", achievement.metadata, "miscrits")

    if SteamEngine.initialized and Server.Player.steam != null and int(Server.Player.steam) == SteamEngine.api.getSteamID():
        if not SteamEngine.api.setAchievement("%d" % achievement.id):
            printerr("Failed to set achievement: %d" % achievement.id)
            return

        if not SteamEngine.api.storeStats():
            printerr("Failed to store achievements")

func _on_exit_pressed() -> void :
    SoundManager.play_current_main()
    super._on_exit_pressed()
