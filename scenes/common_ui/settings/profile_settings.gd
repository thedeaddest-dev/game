extends Control
class_name ProfileSettings

var _picker
var android_picker
var file_dialog: FileDialog
var curr_image: Image
var regex = RegEx.new()

func _ready():
    regex.compile("^[a-zA-Z0-9 ]*$")
    %input.text = Server.Player.display_name

    file_dialog = FileDialog.new()
    add_child(file_dialog)

    if Server.Player.has_image:
        %loading.visible = true
        HttpService.image_loaded.connect( func(_id): %loading.visible = false)
        HttpService.load_avatar( %pfp, Server.Player.user_id, null, true)

    if Engine.has_singleton("PhotoPicker"):
        _picker = Engine.get_singleton("PhotoPicker")
        _picker.image_picked.connect(set_image)
        _picker.permission_updated.connect(_permission_updated)


    printt("GodotFilePicker", Engine.has_singleton("GodotFilePicker"))
    printt("AndroidFilePicker", Engine.has_singleton("AndroidFilePicker"))

    if Engine.has_singleton("GodotFilePicker"):
        android_picker = Engine.get_singleton("GodotFilePicker")
        android_picker.file_picked.connect(_on_file_picked)

    if Engine.has_singleton("AndroidFilePicker"):
        android_picker = Engine.get_singleton("AndroidFilePicker")
        android_picker.file_picked.connect(_on_file_picked)


    file_dialog.access = FileDialog.ACCESS_FILESYSTEM
    file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    file_dialog.use_native_dialog = true
    file_dialog.title = "Select Image to Upload"
    file_dialog.filters = ["*.png", "*.jpg", "*.jpeg"]


    file_dialog.file_selected.connect(_on_image_selected)

func _permission_updated(_target, status):
    match (status):
        _picker.PERMISSION_STATUS_DENIED:
            Main.show_popup("Please allow gallery permission to upload images")

func _on_file_picked(temp_path: String, mime_type: String) -> void :
    var image = Image.new()
    var error = image.load(temp_path)

    if error != OK:
        printerr("Error loading image: ", error)
        return

    set_image(image)

func _on_image_selected(path: String):
    var image = Image.new()
    var error = image.load(path)

    if error != OK:
        printerr("Error loading image: ", error)
        return

    set_image(image)

func set_image(image: Image):
    curr_image = image
    var texture = ImageTexture.create_from_image(image)
    %pfp.texture_normal = texture

func get_image_base64():
    if not curr_image:
        return ""

    var buffer = curr_image.save_png_to_buffer()

    if buffer.size() > 5242880:
        UiManager.release_inputs_block("profile")
        Main.show_popup(tr("USETTINGS_PICTURE_SIZEERROR"))
        return ""

    return Marshalls.raw_to_base64(buffer)

func show_upload_dialog():
    file_dialog.popup_centered(Vector2(800, 600))


func _on_pfp_mouse_entered() -> void :
    UiManager.spawn_tooltip(tr("USETTINGS_CLICK_TO_CHANGE_IMAGE"))
    %hover.visible = true


func _on_pfp_mouse_exited() -> void :
    UiManager.delete_tooltip()
    %hover.visible = false


func _on_pfp_pressed() -> void :
    if OS.has_feature("ios"):
        _picker.request_permission(_picker.PERMISSION_TARGET_PHOTO_LIBRARY)
        _picker.present(_picker.SOURCE_PHOTO_LIBRARY)
    elif OS.has_feature("android"):
        android_picker.openFilePicker("image/*")
    else:

        show_upload_dialog()


func _on_save_pressed():
    await UiManager.block_all_inputs("profile")
    %save.toggle_loading()

    var display_name = %input.text if %input.text != Server.Player.display_name else ""
    if display_name:
        if display_name.length() > 30:
            %save.toggle_loading()
            UiManager.release_inputs_block("profile")
            return await Main.show_popup(tr("USETTINGS_DISPLAYNAME_BIGSIZETERROR"))
        elif display_name.length() < 3:
            %save.toggle_loading()
            UiManager.release_inputs_block("profile")
            return await Main.show_popup(tr("USETTINGS_DISPLAYNAME_SHORTSIZEERROR"))

    var image_data = get_image_base64()
    if curr_image and not image_data:
        %save.toggle_loading()
        return
    else:
        var res = await Server.rpc_call("update_profile", {"displayName": display_name, "image": image_data})
        if not res["success"]:
            var data = res["data"]
            if data.get("invalid", false):
                Main.show_popup(tr("USETTINGS_DISPLAYNAME_NOTALLOWEDERROR"))
            elif data.get("reset", false):
                Main.show_popup(tr("USETTINGS_DISPLAYNAME_WEEKLYLIMITERROR"))
            else:
                Main.show_popup(tr("USETTINGS_DISPLAYNAME_ERROR"))
        else:
            if display_name:
                Server.Player.display_name = display_name
            if curr_image:
                Server.Player.texture = %pfp.texture_normal
                Server.Player.has_image = true
                HttpService.avatars.erase(Server.Player.user_id)

    %save.toggle_loading()
    UiManager.release_all_inputs_block()


func _on_input_text_changed(text: String) -> void :
    %save.disabled = %input.text.length() == 0
    %save.modulate.a = 0.5 if %save.disabled else 1.0

    var cursor_pos = %input.caret_column
    var valid = Utils.get_filtered_text(regex, text, cursor_pos)

    %input.text = valid[0]
    %input.caret_column = cursor_pos - valid[1]
