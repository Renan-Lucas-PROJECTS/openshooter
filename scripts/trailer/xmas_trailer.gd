extends Node3D
## Winter Warfare (1.1.0) cinematic trailer. Recorded by Godot's Movie Maker
## (tools/trailer/make_xmas_trailer.sh); every beat is driven by the clock,
## so the result is the same on every machine.
##
##  1. A snowman in the snowy Neighborhood, the camera slowly closing in.
##  2. A sniper shot from off screen knocks its head off (slow motion).
##  3. The shooter: the player character with a Santa hat and a sniper rifle.
##  4. A tour of the new 1.1.0 interface (the real main menu, with a cursor).
##  5. The camera pulls away, black, and the RL PROJECTS galaxy.

const MAP_INDEX := 0 # Neighborhood
const SNOWMAN_POS := Vector3(0.0, 0.0, 14.0)
const SHOOTER_POS := Vector3(-8.0, 0.0, 15.2)
const SHOT_TIME := 5.0
const HERO_TIME := 6.6
const UI_TIME := 10.0
const CRANE_TIME := 31.0
const BLACK_TIME := 36.0
const SPLASH_TIME := 37.2
const AVATAR_SCENE := preload("res://scenes/player/avatar.tscn")
const MAIN_MENU := preload("res://scenes/ui/main_menu.tscn")
const BLACK_ITALIC := preload("res://assets/fonts/BarlowCondensed-BlackItalic.ttf")
const BOLD := preload("res://assets/fonts/Barlow-Bold.ttf")
const ARROW := preload("res://assets/ui/cursors/arrow.svg")
const SHOT_SOUND := preload("res://audio/shot_sniper.wav")

var t := 0.0
var _world: Node3D
var _camera: Camera3D
var _head: RigidBody3D
var _avatar: Node3D
var _menu: Node
var _overlay: CanvasLayer
var _title: Control
var _card: Control
var _black: ColorRect
var _cursor: TextureRect
var _pointer := Vector2(640, 360)
var _scrim: ColorRect
var _done := {}

## Device id of the mouse events the trailer injects; anything else (the real
## mouse over the window while recording) is ignored.
const FAKE_MOUSE := 4242


func _input(event: InputEvent) -> void:
	if event is InputEventMouse and event.device != FAKE_MOUSE:
		get_viewport().set_input_as_handled()


func _ready() -> void:
	# Exactly the 1280x720 layout the menus are designed for, scaled to the
	# recording size: "keep" never widens the base area, whatever size the
	# window manager gives the window.
	var win := get_window()
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	win.content_scale_size = Vector2i(1280, 720)
	_overlay = CanvasLayer.new()
	_overlay.layer = 100
	add_child(_overlay)
	_world = Node3D.new()
	add_child(_world)
	var map: Node = MapDB.instantiate(MAP_INDEX)
	_world.add_child(map)
	_snowman()
	_shooter()
	_camera = Camera3D.new()
	_camera.fov = 55.0
	_world.add_child(_camera)
	_camera.current = true
	Music.play("menu", 0.0)
	_title = _make_title()
	_scrim = ColorRect.new()
	_scrim.color = Color(0.02, 0.025, 0.04, 0.0)
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_scrim)
	_card = _make_card()
	_black = ColorRect.new()
	# The film opens on black and fades into the snowman.
	_black.color = Color(0.02, 0.02, 0.03, 1.0)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_black)
	_cursor = TextureRect.new()
	_cursor.texture = ARROW
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.visible = false
	var top := CanvasLayer.new()
	top.layer = 128
	add_child(top)
	top.add_child(_cursor)


# ------------------------------------------------------------------ world
func _part(parent: Node3D, pos: Vector3, size: Vector3, color: Color, shape := Block.Shape.BOX, collide := false) -> void:
	var b := Block.new()
	b.shape = shape
	b.position = pos
	b.size = size
	b.color = color
	b.collide = collide
	parent.add_child(b)


## Holiday._snowman, with the head (face and hat) as a loose rigid body.
func _snowman() -> void:
	var g := Node3D.new()
	g.position = SNOWMAN_POS
	g.rotation.y = PI # looking at the camera (+Z)
	_world.add_child(g)
	_part(g, Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 1.0), Holiday.WHITE, Block.Shape.SPHERE, true)
	_part(g, Vector3(0, 1.25, 0), Vector3(0.74, 0.74, 0.74), Holiday.WHITE, Block.Shape.SPHERE, true)
	for y in [1.15, 1.32, 1.49]:
		_part(g, Vector3(0, y, -0.36), Vector3(0.07, 0.07, 0.04), Holiday.COAL)
	_part(g, Vector3(0, 1.6, 0), Vector3(0.6, 0.1, 0.6), Holiday.RED, Block.Shape.CYLINDER)
	_part(g, Vector3(0.18, 1.45, -0.26), Vector3(0.12, 0.3, 0.05), Holiday.RED)
	_head = RigidBody3D.new()
	_head.position = Vector3(0, 1.82, 0)
	_head.freeze = true
	_head.mass = 2.0
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.26
	shape.shape = sphere
	_head.add_child(shape)
	g.add_child(_head)
	_part(_head, Vector3.ZERO, Vector3(0.52, 0.52, 0.52), Holiday.WHITE, Block.Shape.SPHERE)
	_part(_head, Vector3(-0.1, 0.08, -0.24), Vector3(0.06, 0.06, 0.04), Holiday.COAL)
	_part(_head, Vector3(0.1, 0.08, -0.24), Vector3(0.06, 0.06, 0.04), Holiday.COAL)
	_part(_head, Vector3(0, -0.02, -0.33), Vector3(0.07, 0.07, 0.22), Holiday.CARROT)
	_part(_head, Vector3(0, 0.24, 0), Vector3(0.6, 0.04, 0.6), Holiday.COAL, Block.Shape.CYLINDER)
	_part(_head, Vector3(0, 0.42, 0), Vector3(0.38, 0.34, 0.38), Holiday.COAL, Block.Shape.CYLINDER)
	_part(_head, Vector3(0, 0.30, 0), Vector3(0.4, 0.07, 0.4), Holiday.RED, Block.Shape.CYLINDER)


func _shooter() -> void:
	var a = AVATAR_SCENE.instantiate()
	_world.add_child(a)
	a.setup(Config.shirt, Config.pants, Config.skin, Config.look, Config.hair)
	var gun: Node3D = WeaponDB.get_data(WeaponDB.SNIPER).model.instantiate()
	a.hand.add_child(gun)
	a.foregrip = gun.get_node_or_null("Foregrip")
	a.held_weapon = gun
	a.position = SHOOTER_POS
	var to := SNOWMAN_POS - SHOOTER_POS
	a.rotation.y = atan2(-to.x, -to.z)
	_avatar = a


func _fire() -> void:
	var muzzle := SHOOTER_POS + Vector3(0, 1.45, 0) + (SNOWMAN_POS - SHOOTER_POS).normalized() * 0.9
	var hit: Vector3 = _head.global_position
	# Tracer.
	var tracer := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var length := muzzle.distance_to(hit)
	mesh.size = Vector3(0.03, 0.03, length)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.5)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.7, 0.3)
	mat.emission_energy_multiplier = 4.0
	tracer.mesh = mesh
	tracer.material_override = mat
	_world.add_child(tracer)
	tracer.global_position = (muzzle + hit) * 0.5
	tracer.look_at(hit)
	get_tree().create_timer(0.08, true, false, true).timeout.connect(tracer.queue_free)
	var sfx := AudioStreamPlayer.new()
	sfx.stream = SHOT_SOUND
	sfx.volume_db = -2.0
	add_child(sfx)
	sfx.play()
	# The head flies off, spinning; a puff of snow where it was.
	_head.freeze = false
	var push := (hit - muzzle).normalized()
	_head.apply_central_impulse((push * 5.0 + Vector3(0, 4.5, 0)) * _head.mass)
	_head.apply_torque_impulse(Vector3(2.5, -1.5, 3.0))
	var puff := CPUParticles3D.new()
	puff.one_shot = true
	puff.amount = 60
	puff.lifetime = 1.4
	puff.explosiveness = 1.0
	puff.spread = 180.0
	puff.initial_velocity_min = 1.5
	puff.initial_velocity_max = 4.0
	puff.gravity = Vector3(0, -5, 0)
	puff.scale_amount_min = 0.04
	puff.scale_amount_max = 0.1
	var dot := SphereMesh.new()
	dot.radius = 0.5
	dot.height = 1.0
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color(0.95, 0.97, 1.0)
	dot.material = snow
	puff.mesh = dot
	_world.add_child(puff)
	puff.global_position = hit
	puff.emitting = true
	Engine.time_scale = 0.3


# ------------------------------------------------------------------ overlay
func _label(text: String, font: Font, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	# A dark outline keeps the text readable over snow.
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.025, 0.04, 0.85))
	l.add_theme_constant_override("outline_size", maxi(4, size / 8))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _make_title() -> Control:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	box.position = Vector2(340, 520)
	box.size = Vector2(600, 150)
	box.add_theme_constant_override("separation", -8)
	box.add_child(_label("OPENSHOOTER  ·  CHRISTMAS EDITION", BOLD, 16, Color(1, 0.541, 0.122)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_label("WINTER ", BLACK_ITALIC, 96, Color(0.95, 0.95, 0.93)))
	row.add_child(_label("WARFARE", BLACK_ITALIC, 96, Color(1, 0.541, 0.122)))
	box.add_child(row)
	box.modulate.a = 0.0
	_overlay.add_child(box)
	return box


func _make_card() -> Control:
	var box := VBoxContainer.new()
	box.position = Vector2(290, 190)
	box.size = Vector2(700, 340)
	box.add_theme_constant_override("separation", 4)
	var logo := TextureRect.new()
	logo.texture = load(Holiday.LOGO_PATH)
	logo.custom_minimum_size = Vector2(170, 170)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(logo)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_label("OPEN", BLACK_ITALIC, 96, Color(0.95, 0.95, 0.93)))
	row.add_child(_label("SHOOTER", BLACK_ITALIC, 96, Color(1, 0.541, 0.122)))
	box.add_child(row)
	box.add_child(_label("WINTER WARFARE  ·  v1.1.0  ·  FREE ON PC & ANDROID", BOLD, 20, Color(0.86, 0.88, 0.92)))
	box.modulate.a = 0.0
	_overlay.add_child(box)
	return box


# ------------------------------------------------------------------ UI tour
## Cursor path: [time from UI_TIME, base-resolution position, action].
## Every screen is reached the way a player would: Home → Modes → Back →
## Home → Locker → Discard → Home → Settings → Back → Home. "click:X" sends
## a real click at the cursor; X is the screen it must lead to.
const TOUR := [
	[0.0, Vector2(640, 470), ""],
	[1.0, Vector2(640, 470), ""],
	[2.4, Vector2(1030, 637), ""],
	[3.4, Vector2(1030, 637), ""],
	[4.4, Vector2(1072, 229), ""],
	[4.9, Vector2(1072, 229), "click:Modes"],
	[5.9, Vector2(1072, 229), ""],
	[7.0, Vector2(620, 250), ""],
	[8.0, Vector2(1120, 240), ""],
	[9.4, Vector2(1150, 106), ""],
	[9.7, Vector2(1150, 106), "click:Home"],
	[10.3, Vector2(1150, 106), ""],
	[11.2, Vector2(178, 339), ""],
	[11.5, Vector2(178, 339), "click:Locker"],
	[12.4, Vector2(178, 339), ""],
	[13.4, Vector2(1150, 160), ""],
	[14.4, Vector2(1210, 240), ""],
	[15.4, Vector2(895, 622), ""],
	[15.7, Vector2(895, 622), "click:Home"],
	[16.3, Vector2(895, 622), ""],
	[17.2, Vector2(1146, 48), ""],
	[17.5, Vector2(1146, 48), "click:Settings"],
	[18.4, Vector2(1146, 48), ""],
	[19.2, Vector2(900, 265), ""],
	[19.9, Vector2(1000, 300), ""],
	[20.5, Vector2(1135, 75), ""],
	[20.7, Vector2(1135, 75), "click:Home"],
	[21.0, Vector2(1135, 75), ""],
]

## Captions over the tour: [from, to, eyebrow, title].
const CAPTIONS := [
	[0.6, 4.7, "1.1.0  ·  NEW UI", "THE NEW LOBBY"],
	[5.6, 9.5, "1.1.0  ·  NEW UI", "PICK A MODE & MAP"],
	[12.0, 15.5, "1.1.0  ·  NEW LOCKER", "DRESS UP YOUR PLAYER"],
	[18.2, 20.6, "1.1.0  ·  NEW UI", "SETTINGS, YOUR WAY"],
]

var _caption: Control
var _caption_eyebrow: Label
var _caption_title: Label


func _make_caption() -> void:
	_caption = Control.new()
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slab := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 0.541, 0.122)
	sb.skew = Vector2(0.24, 0)
	slab.add_theme_stylebox_override("panel", sb)
	slab.position = Vector2(-30, 30)
	slab.size = Vector2(560, 84)
	slab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.add_child(slab)
	_caption_eyebrow = _label("", BOLD, 16, Color(0.95, 0.95, 0.93))
	_caption_eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_caption_eyebrow.position = Vector2(14, 0)
	_caption.add_child(_caption_eyebrow)
	_caption_title = _label("", BLACK_ITALIC, 64, Color(0.067, 0.067, 0.067))
	_caption_title.remove_theme_constant_override("outline_size")
	_caption_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_caption_title.position = Vector2(14, 30)
	_caption.add_child(_caption_title)
	_caption.position = Vector2(-700, 520)
	_overlay.add_child(_caption)


## Slides the current caption in from the left and out again.
func _captions(local: float) -> void:
	if _caption == null:
		_make_caption()
	var shown := false
	for c in CAPTIONS:
		if local >= c[0] and local < c[1]:
			shown = true
			_caption_eyebrow.text = c[2]
			_caption_title.text = c[3]
			var into := clampf((local - c[0]) / 0.45, 0.0, 1.0)
			var out := clampf((local - (c[1] - 0.35)) / 0.35, 0.0, 1.0)
			var ein := 1.0 - pow(1.0 - into, 3.0)
			var eout := out * out * out
			_caption.position.x = lerpf(-640.0, 60.0, ein) - 700.0 * eout
			_caption.modulate.a = ein * (1.0 - eout)
	_caption.visible = shown


func _start_ui() -> void:
	Engine.time_scale = 1.0
	_world.queue_free()
	_menu = MAIN_MENU.instantiate()
	add_child(_menu)
	# The trailer always tours the snowy Neighborhood.
	var old: Node = _menu.get_child(0)
	old.queue_free()
	var map: Node = MapDB.instantiate(MAP_INDEX)
	_menu.add_child(map)
	_menu.move_child(map, 0)
	_cursor.visible = true


func _move_pointer(base: Vector2) -> void:
	_pointer = base
	_cursor.position = base - Vector2(4, 3)
	var ev := InputEventMouseMotion.new()
	ev.device = FAKE_MOUSE
	# Base 1280x720 → window pixels (scale and letterbox offset).
	ev.position = get_viewport().get_final_transform() * base
	ev.global_position = ev.position
	Input.parse_input_event(ev)


func _tour(local: float) -> void:
	for i in TOUR.size() - 1:
		var a: Array = TOUR[i]
		var b: Array = TOUR[i + 1]
		if local >= a[0] and local < b[0]:
			var u := smoothstep(0.0, 1.0, (local - a[0]) / (b[0] - a[0]))
			_move_pointer((a[1] as Vector2).lerp(b[1], u))
		var action: String = a[2]
		if action != "" and local >= a[0] and not _done.has(i):
			_done[i] = true
			_click()
			_done["expect"] = [action.get_slice(":", 1), a[0] + 0.4]
	# If a click missed its button, open the screen it was meant to open so
	# the recording never stalls (with the click sound the button would make).
	if _done.has("expect"):
		var e: Array = _done["expect"]
		if local >= e[1]:
			_done.erase("expect")
			if _menu.current_screen() != e[0]:
				push_warning("trailer: click missed, opening %s" % e[0])
				Sfx.play("switch", -8.0)
				_menu.show_screen(e[0])


## A real left click at the cursor (press + release).
func _click() -> void:
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.device = FAKE_MOUSE
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = get_viewport().get_final_transform() * _pointer
		ev.global_position = ev.position
		Input.parse_input_event(ev)


# ------------------------------------------------------------------ timeline
func _process(delta: float) -> void:
	# Real seconds, even while Engine.time_scale slows the action down.
	t += delta / maxf(Engine.time_scale, 0.001)
	if t < UI_TIME:
		_film(delta)
	elif t < CRANE_TIME:
		if _menu == null:
			_start_ui()
		_black.color.a = 1.0 - smoothstep(UI_TIME, UI_TIME + 0.6, t)
		_tour(t - UI_TIME)
		_captions(t - UI_TIME)
	elif t < SPLASH_TIME:
		_crane()
	elif not _done.has("splash"):
		_done["splash"] = true
		_card.visible = false
		_cursor.visible = false
		if Music.has_method("stop"):
			Music.call("stop")
		var splash := RLProjectsSplash.new()
		_overlay.add_child(splash)
		splash.finished.connect(func(): get_tree().quit())


func _film(delta: float) -> void:
	if _avatar:
		_avatar.menu_preview(delta)
	var face := SNOWMAN_POS + Vector3(0, 1.82, 0)
	if t < SHOT_TIME + 1.6:
		# Slow push toward the snowman's face.
		var u := smoothstep(0.0, 1.0, t / (SHOT_TIME + 1.6))
		_camera.global_position = SNOWMAN_POS + Vector3(0.7, 1.75, 4.6).lerp(Vector3(0.35, 1.85, 2.4), u)
		_camera.look_at(face.lerp(SNOWMAN_POS + Vector3(0, 1.55, 0), u * 0.3))
		if t >= SHOT_TIME and not _done.has("shot"):
			_done["shot"] = true
			_fire()
		if t > SHOT_TIME + 1.2:
			Engine.time_scale = minf(1.0, Engine.time_scale + delta * 2.0)
	else:
		Engine.time_scale = 1.0
		# The shooter: low angle, slow orbit, title over it.
		var k := (t - HERO_TIME) / (UI_TIME - HERO_TIME)
		var ang := lerpf(-0.9, -0.55, k)
		var pivot := SHOOTER_POS + Vector3(0, 1.25, 0)
		_camera.global_position = pivot + Vector3(cos(ang), 0.0, -sin(ang)) * 2.6 + Vector3(0, -0.35, 0)
		_camera.look_at(pivot + Vector3(0, 0.15, 0))
		_title.modulate.a = smoothstep(0.0, 0.5, t - HERO_TIME - 0.3) * (1.0 - smoothstep(UI_TIME - 0.6, UI_TIME, t))
	# Fade in from black at the start; through black into the interface.
	_black.color.a = maxf(1.0 - smoothstep(0.3, 2.2, t), smoothstep(UI_TIME - 0.4, UI_TIME, t))


func _crane() -> void:
	if not _done.has("crane"):
		_done["crane"] = true
		if _caption:
			_caption.visible = false
		_menu.set_process(false)
		(_menu.get_node("UI") as CanvasLayer).visible = false
		_cursor.visible = false
		_done["crane_from"] = (_menu.camera as Camera3D).global_position
	_black.color.a = 1.0 - smoothstep(CRANE_TIME, CRANE_TIME + 0.6, t)
	var k := smoothstep(0.0, 1.0, (t - CRANE_TIME) / (BLACK_TIME - CRANE_TIME))
	var cam := _menu.camera as Camera3D
	var from: Vector3 = _done["crane_from"]
	cam.global_position = from.lerp(Vector3(0, 32, 58), k)
	cam.look_at(Vector3(0, 1.2, 0).lerp(Vector3(0, 0, -6), k))
	_card.modulate.a = smoothstep(CRANE_TIME + 0.8, CRANE_TIME + 1.6, t) * (1.0 - smoothstep(BLACK_TIME - 0.3, BLACK_TIME, t))
	# Darken the snowy view behind the logo so it reads clearly.
	_scrim.color.a = 0.6 * _card.modulate.a
	if t >= BLACK_TIME:
		_black.color.a = smoothstep(BLACK_TIME, BLACK_TIME + 0.8, t)
