extends Node3D
## Renders the 1920x1080 Winter Warfare hero frame used by the README banner,
## release banner and trailer thumbnail: the player character with the Santa
## hat and sniper rifle facing the camera in the snowy Neighborhood.
##
##   godot --path . res://tools/release/render_xmas_hero.tscn -- --out=hero.png

const MAP_INDEX := 0 # Neighborhood
const AVATAR_POS := Vector3(-0.8, 0.0, 14.0)
const SNOWMAN_POS := Vector3(-2.7, 0.0, 13.0)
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
	_avatar.position = AVATAR_POS
	_snowman()

	# Full-body hero shot in the snowy street: camera pulled back with a
	# narrower lens so the whole character (hat to shoes) fits in the banner
	# height, framed on the right third for the lettering.
	var camera := Camera3D.new()
	camera.fov = 38.0
	add_child(camera)
	camera.current = true
	var dist := 10.7
	var center := AVATAR_POS + Vector3(0, 1.38, 0)
	camera.global_position = Vector3(0.7, 1.38, AVATAR_POS.z + dist)
	var forward := center - camera.global_position
	forward.y = 0.0
	forward = forward.normalized()
	var right := forward.cross(Vector3.UP).normalized()
	var half_w := 960.0
	var aspect := 1920.0 / 1080.0
	var tan_half_h := tan(deg_to_rad(camera.fov * 0.5)) * aspect
	# Put the character centre at ~68% of the frame width (x ≈ 1305).
	var shift := ((1305.0 - half_w) / half_w) * tan_half_h * dist
	camera.look_at(center - right * shift, Vector3.UP)
	var to_cam := camera.global_position - _avatar.position
	# Local -Z is the character's face; point it at the camera.
	_avatar.rotation.y = atan2(-to_cam.x, -to_cam.z)

	# Settle the menu showcase stand pose (still inside the idle pause, so no
	# random emote fires).
	for i in 80:
		_avatar.menu_preview(0.016)
	_run.call_deferred()


func _part(parent: Node3D, pos: Vector3, size: Vector3, color: Color, shape := Block.Shape.BOX) -> void:
	var b := Block.new()
	b.shape = shape
	b.position = pos
	b.size = size
	b.color = color
	b.collide = false
	parent.add_child(b)


## Snowman beside the character (similar to Holiday._snowman).
func _snowman() -> void:
	var g := Node3D.new()
	g.position = SNOWMAN_POS
	g.rotation.y = PI
	add_child(g)
	_part(g, Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 1.0), Holiday.WHITE, Block.Shape.SPHERE)
	_part(g, Vector3(0, 1.25, 0), Vector3(0.74, 0.74, 0.74), Holiday.WHITE, Block.Shape.SPHERE)
	_part(g, Vector3(0, 1.82, 0), Vector3(0.52, 0.52, 0.52), Holiday.WHITE, Block.Shape.SPHERE)
	for y in [1.7, 1.84, 1.98]:
		_part(g, Vector3(0, y, -0.27), Vector3(0.07, 0.07, 0.04), Holiday.COAL)
	_part(g, Vector3(-0.1, 1.9, -0.26), Vector3(0.06, 0.06, 0.04), Holiday.COAL)
	_part(g, Vector3(0.1, 1.9, -0.26), Vector3(0.06, 0.06, 0.04), Holiday.COAL)
	_part(g, Vector3(0, 1.8, -0.35), Vector3(0.07, 0.07, 0.22), Holiday.CARROT)
	_part(g, Vector3(0, 2.1, 0), Vector3(0.6, 0.04, 0.6), Holiday.COAL, Block.Shape.CYLINDER)
	_part(g, Vector3(0, 2.27, 0), Vector3(0.38, 0.34, 0.38), Holiday.COAL, Block.Shape.CYLINDER)
	_part(g, Vector3(0, 2.16, 0), Vector3(0.4, 0.07, 0.4), Holiday.RED, Block.Shape.CYLINDER)
	_part(g, Vector3(0, 1.5, 0), Vector3(0.76, 0.1, 0.76), Holiday.RED, Block.Shape.CYLINDER)
	_part(g, Vector3(0.2, 1.34, -0.3), Vector3(0.12, 0.3, 0.05), Holiday.RED)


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
