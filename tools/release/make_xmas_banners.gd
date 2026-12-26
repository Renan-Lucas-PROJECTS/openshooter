extends SceneTree
## Renders the Winter Warfare (1.1.0) release-notes banner and trailer
## thumbnail with the game fonts. The backgrounds come from
## tools/release/render_xmas_hero.tscn (the character facing the camera in the
## snowy Neighborhood).
##
##   godot --path . --script res://tools/release/make_xmas_banners.gd -- \
##       BG_BANNER.png BG_THUMB.png OUT_DIR [DURATION]
##
## Writes OUT_DIR/banner.png (1600x600) and OUT_DIR/trailer-thumb.png (1280x540).

const ACCENT := Color("#f5a524")
const TEXT := Color("#f1f5fa")
const MUTED := Color("#b7c2d0")
const DARK := Color(0.02, 0.03, 0.05)
const VERSION := "1.1.0"
const LOGO := "res://assets/icons/icon_holiday.svg"

var duration := "1:42"
var display_bold: Font = load("res://assets/fonts/BarlowCondensed-BlackItalic.ttf")
var bold_c: Font = load("res://assets/fonts/BarlowCondensed-Bold.ttf")
var semi: Font = load("res://assets/fonts/Barlow-SemiBold.ttf")
var medium: Font = load("res://assets/fonts/Barlow-Medium.ttf")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 3:
		printerr("usage: -- BG_BANNER BG_THUMB OUT_DIR [DURATION]")
		quit(1)
		return
	if a.size() > 3:
		duration = a[3]
	await _render(Vector2i(1600, 600), _banner(a[0]), a[2] + "/banner.png")
	await _render(Vector2i(1280, 540), _thumb(a[1]), a[2] + "/trailer-thumb.png")
	quit()


func _render(size: Vector2i, root: Control, path: String) -> void:
	var vp := SubViewport.new()
	vp.size = size
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(vp)
	root.size = size
	vp.add_child(root)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(path)
	print("saved ", path)
	vp.queue_free()


func _font(base: Font, spacing := 0) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = base
	f.spacing_glyph = spacing
	return f


func _label(text: String, font: Font, px: int, color: Color, spacing := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", _font(font, spacing))
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_y", 3)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Places the trailer frame so its subject (hero shot) sits on the right side,
## leaving the left side free for the lettering.
func _background(path: String, parent: Control, size: Vector2i, scale: float, focus: Vector2, target: Vector2) -> void:
	var tex := ImageTexture.create_from_image(Image.load_from_file(path))
	var bg := TextureRect.new()
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = Vector2(tex.get_width(), tex.get_height()) * scale
	bg.position = target - focus * scale
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	# Left-to-right shade: the text side stays deep and readable while the
	# snowy scene opens up on the right.
	var g := Gradient.new()
	g.set_color(0, Color(DARK.r, DARK.g, DARK.b, 0.95))
	g.set_color(1, Color(DARK.r, DARK.g, DARK.b, 0.0))
	g.add_point(0.36, Color(DARK.r, DARK.g, DARK.b, 0.88))
	g.add_point(0.58, Color(DARK.r, DARK.g, DARK.b, 0.48))
	g.add_point(0.78, Color(DARK.r, DARK.g, DARK.b, 0.10))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_LINEAR
	gt.fill_from = Vector2(0, 0.5)
	gt.fill_to = Vector2(1, 0.5)
	gt.width = 256
	gt.height = 8
	var shade := TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.size = size
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(shade)
	# Gentle top/bottom darkening so the accent bars sit cleanly.
	var vg := Gradient.new()
	vg.set_color(0, Color(DARK.r, DARK.g, DARK.b, 0.35))
	vg.set_color(1, Color(DARK.r, DARK.g, DARK.b, 0.55))
	vg.add_point(0.22, Color(DARK.r, DARK.g, DARK.b, 0.0))
	vg.add_point(0.78, Color(DARK.r, DARK.g, DARK.b, 0.0))
	var vgt := GradientTexture2D.new()
	vgt.gradient = vg
	vgt.fill = GradientTexture2D.FILL_LINEAR
	vgt.fill_from = Vector2(0.5, 0)
	vgt.fill_to = Vector2(0.5, 1)
	vgt.width = 8
	vgt.height = 256
	var vshade := TextureRect.new()
	vshade.texture = vgt
	vshade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vshade.stretch_mode = TextureRect.STRETCH_SCALE
	vshade.size = size
	vshade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(vshade)


func _bar(parent: Control, top: bool, height := 5) -> void:
	var r := ColorRect.new()
	r.color = ACCENT
	r.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
	if top:
		r.offset_bottom = height
	else:
		r.offset_top = -height
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)


func _row(parent: Control, pos: Vector2, separation := 0) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.position = pos
	row.add_theme_constant_override("separation", separation)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	return row


func _logo(parent: Control, pos: Vector2, px: float) -> void:
	var logo := TextureRect.new()
	logo.texture = load(LOGO)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = pos
	logo.size = Vector2(px, px)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(logo)


func _banner(bg_path: String) -> Control:
	var root := Control.new()
	root.clip_contents = true
	_background(bg_path, root, Vector2i(1600, 600), 1.05, Vector2(1320, 547), Vector2(1340, 300))
	_logo(root, Vector2(64, 134), 124)

	var eyebrow := _label("RL PROJECTS   ·   RELEASE NOTES   ·   CHRISTMAS EDITION", semi, 22, ACCENT, 4)
	eyebrow.position = Vector2(218, 112)
	root.add_child(eyebrow)

	# OPENSHOOTER (matches the in-game/trailer wordmark).
	var title_row := _row(root, Vector2(210, 134), 0)
	title_row.add_child(_label("OPEN", display_bold, 138, TEXT, 1))
	title_row.add_child(_label("SHOOTER", display_bold, 138, ACCENT, 1))

	# WINTER WARFARE + version chip.
	var sub_row := _row(root, Vector2(212, 278), 16)
	sub_row.add_child(_label("WINTER ", display_bold, 68, TEXT, 2))
	sub_row.add_child(_label("WARFARE", display_bold, 68, ACCENT, 2))
	var chip := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.08, 0.78)
	sb.border_color = Color(TEXT.r, TEXT.g, TEXT.b, 0.45)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 13
	sb.content_margin_right = 13
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	chip.add_theme_stylebox_override("panel", sb)
	chip.add_child(_label("v%s" % VERSION, bold_c, 28, TEXT, 2))
	sub_row.add_child(chip)

	var rule := ColorRect.new()
	rule.color = ACCENT
	rule.position = Vector2(218, 378)
	rule.size = Vector2(170, 4)
	root.add_child(rule)

	var tagline := _label("The Christmas edition  ·  Free and open-source LAN shooter", medium, 28, TEXT, 0)
	tagline.position = Vector2(218, 396)
	root.add_child(tagline)

	var platforms := _label("WINDOWS   ·   LINUX   ·   MACOS   ·   ANDROID", semi, 19, MUTED, 4)
	platforms.position = Vector2(218, 452)
	root.add_child(platforms)

	_bar(root, true)
	_bar(root, false)
	return root


func _thumb(bg_path: String) -> Control:
	var root := Control.new()
	root.clip_contents = true
	_background(bg_path, root, Vector2i(1280, 540), 0.86, Vector2(1320, 547), Vector2(1080, 270))
	_logo(root, Vector2(64, 42), 72)

	# Play button: accent disc with a dark triangle.
	var circle := Panel.new()
	circle.position = Vector2(72, 198)
	circle.size = Vector2(128, 128)
	var sb := StyleBoxFlat.new()
	sb.bg_color = ACCENT
	sb.set_corner_radius_all(64)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 18
	sb.anti_aliasing = true
	circle.add_theme_stylebox_override("panel", sb)
	root.add_child(circle)
	var tri := Polygon2D.new()
	tri.color = Color("#14171c")
	tri.polygon = PackedVector2Array([Vector2(50, 36), Vector2(50, 92), Vector2(96, 64)])
	circle.add_child(tri)

	var eyebrow := _label("WATCH THE TRAILER", display_bold, 62, TEXT, 2)
	eyebrow.position = Vector2(228, 184)
	root.add_child(eyebrow)
	var title_row := _row(root, Vector2(232, 258), 0)
	title_row.add_child(_label("WINTER ", display_bold, 34, TEXT, 1))
	title_row.add_child(_label("WARFARE", display_bold, 34, ACCENT, 1))
	var meta := _label("OPENSHOOTER %s   ·   %s   ·   1080P" % [VERSION, duration], semi, 20, MUTED, 3)
	meta.position = Vector2(232, 310)
	root.add_child(meta)

	_bar(root, true)
	_bar(root, false)
	return root
