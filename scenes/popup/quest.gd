extends PopupMain
class_name QuestPopup

var achievement: Achievement

func setup(_notif: NakamaAPI.ApiNotification, data: Dictionary):
    if data.get("completed", false):
        SoundManager.play_once("ui/achievement")
    achievement = Achievement.new(data)
    Server.Player.update_balance()
    %quest_container.setup(achievement, "popup")
    set_steam_achievement()

func set_steam_achievement():
    if SteamEngine.initialized and Server.Player.steam != null and int(Server.Player.steam) == SteamEngine.api.getSteamID():
        if not achievement.completed:
            return

        if not SteamEngine.api.setAchievement("%d" % achievement.id):
            printerr("Failed to set achievement: %d" % achievement.id)
            return

        if not SteamEngine.api.storeStats():
            printerr("Failed to store achievements")


func _on_exit_pressed() -> void :
    super._on_exit_pressed()
