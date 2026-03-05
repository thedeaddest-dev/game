extends PanelContainer
class_name CommonTooltip

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var screensize = Vector2(0, 0)
var adj_pos = Vector2()


func _enter_tree() -> void :
    self.position = get_mouse_position()


func spawn(text):
    %title.text = text
    animation_player.play("appear")


func exit():
    animation_player.play_backwards("appear")
    await animation_player.animation_finished
    self.queue_free()


func _on_timer_timeout() -> void :
    exit()


func _process(_delta):
    var cursor_pos = get_global_mouse_position()
    adj_pos.x = clamp(cursor_pos.x + 20, 0, screensize.x - self.size.x - 20)
    adj_pos.y = clamp(cursor_pos.y + 20, 0, screensize.y - self.size.y - 20)
    set_position(adj_pos)


func get_mouse_position() -> Vector2:
    var global_mouse: Vector2 = get_global_mouse_position()
    global_mouse.x += 10
    global_mouse.y += 10
    return global_mouse
