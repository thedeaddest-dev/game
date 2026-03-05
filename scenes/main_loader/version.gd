extends Node

signal has_downtime(status: bool)

func check_for_downtime():
    if Server.dev:
        await Utils.sleep(1)
        has_downtime.emit(false)
        return
    var http_request = HTTPRequest.new()
    add_child(http_request)
    http_request.connect("request_completed", _on_downtime_response)

    var error = http_request.request(Server.CDN_URL + "/downtime")
    if error != OK:
        push_error("Downtime HTTP request failed")
        has_downtime.emit(true)

func _on_downtime_response(_result, response_code, _headers, _body):
    if response_code == 200:
        has_downtime.emit(true)

    has_downtime.emit(false)
