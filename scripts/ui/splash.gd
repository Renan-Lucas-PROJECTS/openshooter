extends Control
## Startup loading screen (after the RL PROJECTS intro): loads the game and its
## menu in the background, with the same card as the match loading screen,
## then opens it already loaded.

const MAIN_SCENE := "res://scenes/main.tscn"
## How fast the bar may move (fraction per second), so it fills smoothly
## even when the loader reports progress in big steps.
const BAR_SPEED := 2.2

var _shown := 0.0
var _done := false

@onready var loading: LoadingScreen = $LoadingScreen


func _ready() -> void:
	ResourceLoader.load_threaded_request(MAIN_SCENE, "", true)
	loading.begin("OPENSHOOTER", "Winter Warfare  ·  1.1.0")
	loading.set_progress(0.0, "LOADING MENU")


func _process(delta: float) -> void:
	if _done:
		return
	var progress := []
	var status := ResourceLoader.load_threaded_get_status(MAIN_SCENE, progress)
	match status:
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_done = true
			push_error("Could not load %s" % MAIN_SCENE)
			get_tree().change_scene_to_file.call_deferred(MAIN_SCENE)
			return
	var target: float = 1.0 if status == ResourceLoader.THREAD_LOAD_LOADED else float(progress[0])
	_shown = move_toward(_shown, target, delta * BAR_SPEED)
	loading.set_progress(_shown, "LOADING MENU")
	if status == ResourceLoader.THREAD_LOAD_LOADED and _shown >= 1.0:
		_done = true
		_open()


func _open() -> void:
	var scene := ResourceLoader.load_threaded_get(MAIN_SCENE) as PackedScene
	loading.set_progress(1.0, "READY")
	await get_tree().create_timer(0.25).timeout
	get_tree().change_scene_to_packed(scene)
