extends AudioStreamPlayer

var main_volume_db: float = 0

func _ready():
    main_volume_db = self.volume_db

var sequence_cancelled: = false
func play_sequence(paths: Array[String], _bus: String = "SFX"):
    sequence_cancelled = false
    for path in paths:
        if sequence_cancelled:
            break
        await play_main(path)
        await finished

func stop_sequence():
    sequence_cancelled = true

func play_once(path: String, _bus = "SFX"):
    var Audio = AudioStreamPlayer.new()
    Audio.stream = load("res://assets/sounds/" + path + ".mp3")
    add_child(Audio)
    Audio.play()
    Audio.bus = _bus
    await Audio.finished
    Audio.queue_free()


func play_once_return(path: String, _bus = "SFX"):

    var Audio = AudioStreamPlayer.new()
    Audio.stream = load("res://assets/sounds/" + path + ".mp3")
    add_child(Audio)
    Audio.play()
    Audio.bus = _bus
    return Audio


func play_loop(path: String, duration: float):
    var audio = AudioStreamPlayer.new()
    audio.stream = load("res://assets/sounds/" + path + ".mp3")
    audio.stream.loop = true
    audio.bus = "SFX"

    add_child(audio)
    audio.play()

    await get_tree().create_timer(duration).timeout
    if audio:
        audio.stop()
        audio.queue_free()

func stop_loop(path: String):
    for child in get_children():
        if child is AudioStreamPlayer and child.stream == load("res://assets/sounds/" + path + ".mp3"):
            child.stop()
            child.queue_free()

var busy_fade: bool = false

func fadeout_main(custom_time: float = 0.1):
    if busy_fade:
        return
    busy_fade = true

    var fade_tween = create_tween()
    fade_tween.tween_property(self, "volume_db", -80, custom_time).set_trans(Tween.TRANS_QUAD)
    await fade_tween.finished
    busy_fade = false


func fadein_main():
    if busy_fade:
        return
    busy_fade = true

    self.volume_db = main_volume_db
    var fade_tween = create_tween()
    fade_tween.tween_property(self, "volume_db", main_volume_db, 0.1).set_trans(Tween.TRANS_QUAD)
    await fade_tween.finished
    busy_fade = false


func fade_change_music(path: String):
    await fadeout_main()
    await get_tree().process_frame
    stop()
    self.volume_db = main_volume_db
    stream = load("res://assets/sounds/" + path + ".mp3")
    play()


func play_main(path: String):
    stop()
    await fadein_main()
    await get_tree().process_frame
    stream = load("res://assets/sounds/" + path + ".mp3")
    play()


func play_custom_main(path: String):
    fade_change_music(path)


func play_current_main():
    if not Server.Player:
        return
    var area = Server.Player.area.name
    var area_id: int = Server.Player.area.id
    var location = Server.Player.location.name
    var path = null
    match location:
        "village":
            path = "locations/%s/%s" % [location, area]
        "vi_town":
            path = "locations/%s/%s" % [location, area]
        "forest":
            path = "locations/forest/forest"
            if Server.Player.boss_achievements.get("nature_elementum", false):
                if area_id == 4:
                    path += "_post_4"
                else:
                    path += "_post"
        "mount_gemma":
            path = "locations/mount_gemma/mount_gemma"
            if Server.Player.boss_achievements.get("earth_elementum", false):
                path += "_post"
        "sunfall_shores":
            path = "locations/sunfall_shores/region_0%s" % [area_id]
            if area_id == 4 and Server.Player.boss_achievements.get("wind_elementum", false):
                path += "_post"
        "miscrian_jungle":
            path = "locations/miscrian_jungle/region_0%s" % [area_id]
            if area_id == 4 and Server.Player.boss_achievements.get("water_elementum", false):
                path += "_post"
        "mansion":
            if area == location:
                path = "locations/mansion/mansion_yard"
            else:
                path = "locations/mansion/mansion_inside"
        "cave":
            path = "locations/cave/cave"
        "hidden_forest":
            path = "locations/hidden_forest/hidden_forest"
        "moon":
            path = "locations/moon/%s" % area
        "shack":
            path = "locations/shack/%s" % ("shack" if area_id in [1, 2] else "shack_basement")
    var old_path: String = stream.resource_path.replace("res://assets/sounds/", "").replace(".mp3", "")
    if location == "forest":
        if old_path == path:
            return
    fade_change_music(path)


func play_current_battle_sound(battle_type: String, opponent: BattlePlayer):
    if not Server.Player:
        return
    var area = Server.Player.area.name
    var area_id: int = Server.Player.area.id
    var location = Server.Player.location.name

    var sound_name: String = ""
    match battle_type:
        "GlobalBoss":
            sound_name = "battles/ice_tower"
        "Boss":
            var opponent_name: String = opponent.current_name()
            if "elementum" in opponent_name:
                sound_name = "battles/" + location + "_elementum"
            else:
                sound_name = "battles/" + location + "_magicite"
        "Platinum", "Default", "Random":
            if location == "village":
                sound_name = "battles/arena"
            else:
                sound_name = "battles/vi_arena"
        "Duel":
            sound_name = "battles/duel"
        "Daily":
            sound_name = "battles/arena_cross"
        "Campaign":
            sound_name = "battles/" + Utils.get_campaign_property(opponent.level, "sound")
        _:
            match location:
                "mansion":
                    if area == location:
                        sound_name = "battles/mansion_yard"
                    else:
                        sound_name = "battles/mansion_inside"
                "moon":
                    sound_name = "battles/" + area
                "shack":
                    sound_name = "battles/%s" % ("shack" if area_id in [1, 2] else "shack_basement")
                _:
                    sound_name = "battles/" + location

    fade_change_music(sound_name)

func play_shack_basement_boss_defeated():
    stream = load("res://assets/sounds/locations/shack/shack.mp3")
    play()
    var fade_tween = create_tween()
    volume_db = -30
    fade_tween.tween_property(self, "volume_db", main_volume_db, 1.2).set_trans(Tween.TRANS_QUAD)
    await fade_tween.finished

func mute_bus(bus_name: String, mute: bool) -> void :

    AudioServer.set_bus_mute(AudioServer.get_bus_index(bus_name), mute)

func set_bus_volume_db(bus_name: String, bus_volume_db: float):
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus_name), bus_volume_db)
