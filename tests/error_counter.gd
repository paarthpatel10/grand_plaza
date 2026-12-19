extends Logger
## Listens to Godot's error log while the tests run, and counts every error
## (push_error() calls AND script crashes like "Cannot call method on a null value").
## The test runner uses the count to fail any test that logged an error it didn't expect.
## Without this, a test that crashes halfway would still be reported as PASS.

var _mutex := Mutex.new()  # Godot may log errors from other threads, so guard the shared data
var _messages: Array[String] = []


func error_count() -> int:
	_mutex.lock()
	var count := _messages.size()
	_mutex.unlock()
	return count


## The error messages logged since position `from` (an earlier error_count()).
func messages_since(from: int) -> Array[String]:
	_mutex.lock()
	var found := _messages.slice(from)
	_mutex.unlock()
	return found


func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	var text := rationale if rationale != "" else code
	_mutex.lock()
	_messages.append("%s (%s:%d)" % [text, file, line])
	_mutex.unlock()


func _log_message(_message: String, _error: bool) -> void:
	pass  # normal print() output isn't an error; ignore it
