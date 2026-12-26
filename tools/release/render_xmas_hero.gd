extends Node3D
## Renders the 1920x1080 Winter Warfare hero frame used by the README banner,
## release banner and trailer thumbnail: the player character with the Santa
## hat and sniper rifle facing the camera in the snowy Neighborhood.
##
##   godot --path . res://tools/release/render_xmas_hero.tscn -- --out=hero.png

const MAP_INDEX := 0 # Neighborhood
const SHOOTER_POS := Vector3(-8.0, 0.0, 15.2)
const AVATAR_SCENE := preload("res://scenes/player/avatar.tscn")
const SHIRT := Color(0.2, 0.45, 0.85)
const PANTS := Color(0.18, 0.18, 0.22)
const SKIN := Color(0.96, 0.8, 0.64)

var _out := "/tmp/xmas_hero.png"
var _avatar: Avatar


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.substr(6)
	var win := get_window()
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	win.content_scale_size = Vector2i(1920, 1080)
	Config.quality = Config.Quality.HIGH
	Config.render_scale = 1.0
	get_viewport().msaa_3d = Viewport.MSAA_4X

	var map: Node = MapDB.instantiate(MAP_INDEX)
	add_child(map)

	_avatar = AVATAR_SCENE.instantiate()
	add_child(_avatar)
	_avatar.setup(SHIRT, PANTS, SKIN, Cosmetics.defaults(), Cosmetics.DEFAULT_HAIR)
	var gun: Node3D = WeaponDB.get_data(WeaponDB.SNIPER).model.instantiate()
	_avatar.hand.add_child(gun)
	_avatar.foregrip = gun.get_node_or_null("Foregrip")
	_avatar.held_weapon = gun
	_avatar.position = SHOOTER_POS

	# Same low hero camera as the trailer (t = 6.8 s), but the character turns
	# to face it.
	var camera := Camera3D.new()
	camera.fov = 55.0
	add_child(camera)
	camera.current = true
	var pivot := SHOOTER_POS + Vector3(0, 1.25, 0)
	var k := (6.8 - 6.6) / (10.0 - 6.6)
	var ang := lerpf(-0.9, -0.55, k)
	camera.global_position = pivot + Vector3(cos(ang), 0.0, -sin(ang)) * 2.6 + Vector3(0, -0.35, 0)
	camera.look_at(pivot + Vector3(0, 0.15, 0))
	var to_cam := camera.global_position - _avatar.position
	# Local -Z is the character's face; point it at the camera.
	_avatar.rotation.y = atan2(-to_cam.x, -to_cam.z)

	# Settle the menu showcase stand pose (still inside the idle pause, so no
	# random emote fires).
	for i in 80:
		_avatar.menu_preview(0.016)
	_run.call_deferred()


func _run() -> void:
	for i in 10:
		await get_tree().process_frame
		_avatar.menu_preview(0.016)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("hero image: ", img.get_size())
	img.save_png(_out)
	print("saved ", _out)
	get_tree().quit()
