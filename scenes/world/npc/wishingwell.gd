extends AnimatedSprite2D


func _on_check_timeout() -> void :
    var timestamp = Time.get_unix_time_from_system()
    if Server.Player:
        self.visible = timestamp > Server.Player.next_wish_sk
    else:
        self.visible = false
