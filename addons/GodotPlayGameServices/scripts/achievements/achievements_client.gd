@icon("res://addons/GodotPlayGameServices/assets/icons/achievements_client.svg")
class_name PlayGamesAchievementsClient extends Node










signal achievement_unlocked(is_unlocked: bool, achievement_id: String)





signal achievements_loaded(achievements: Array[PlayGamesAchievement])





signal achievement_revealed(is_revealed: bool, achievement_id: String)

func _ready() -> void :
    _connect_signals()

func _connect_signals() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.achievementUnlocked.connect( func(is_unlocked: bool, achievement_id: String):
            achievement_unlocked.emit(is_unlocked, achievement_id)
        )
        GodotPlayGameServices.android_plugin.achievementsLoaded.connect( func(achievements_json: String):
            var safe_array: = GodotPlayGameServices.json_marshaller.safe_parse_array(achievements_json)
            var achievements: Array[PlayGamesAchievement] = []
            for dictionary: Dictionary in safe_array:
                achievements.append(PlayGamesAchievement.new(dictionary))

            achievements_loaded.emit(achievements)
        )
        GodotPlayGameServices.android_plugin.achievementRevealed.connect( func(is_revealed: bool, achievement_id: String):
            achievement_revealed.emit(is_revealed, achievement_id)
        )








func increment_achievement(achievement_id: String, amount: int) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.incrementAchievement(achievement_id, amount)










func load_achievements(force_reload: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadAchievements(force_reload)







func reveal_achievement(achievement_id: String) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.revealAchievement(achievement_id)



func show_achievements() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.showAchievements()







func unlock_achievement(achievement_id: String) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.unlockAchievement(achievement_id)
