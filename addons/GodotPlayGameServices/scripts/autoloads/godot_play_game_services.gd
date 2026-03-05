extends Node












signal image_stored(file_path: String)

enum PlayGamesPluginError{
    OK = 0, 
    PLUGIN_NOT_FOUND = 1
}



var android_plugin: Object


var json_marshaller: = JsonMarshaller.new()









func initialize() -> PlayGamesPluginError:
    var plugin_name: = "GodotPlayGameServices"

    if not android_plugin:
        if Engine.has_singleton(plugin_name):
            print("GodotPlayGameServices plugin initialized successfully.")

            android_plugin = Engine.get_singleton(plugin_name)
            android_plugin.initialize()

            android_plugin.imageStored.connect( func(file_path: String):
                image_stored.emit(file_path)
            )
            return PlayGamesPluginError.OK
        else:
            printerr("GodotPlayGameServices not found. Google Play Games Services will not work.")

    return PlayGamesPluginError.PLUGIN_NOT_FOUND





func display_image_in_texture_rect(texture_rect: TextureRect, file_path: String) -> void :
    if FileAccess.file_exists(file_path):
        var image: = Image.load_from_file(file_path)
        texture_rect.texture = ImageTexture.create_from_image(image)
    else:
        print("File %s does not exist." % file_path)
