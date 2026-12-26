extends SceneTree
## Renders the README banner (docs/banner.png, 1600x400) for the Winter
## Warfare (1.1.0) Christmas edition, with the holiday logo (Santa hat).
## The background is rendered by tools/release/render_xmas_hero.tscn:
##
##   godot --path . res://tools/release/render_xmas_hero.tscn -- --out=/tmp/hero.png
##   godot --path . --script res://tools/release/make_readme_banner.gd -- \
##       /tmp/hero.png docs/banner.png

const ACCENT := Color("#f5a524")
const TEXT := Color("#f1f5fa")
const MUTED := Color("#b7c2d0")
const DARK := Color(0.02, 0.03, 0.05)
const VERSION := "1.1.0"
const LOGO := "res://assets/icons/icon_holiday.svg"

var display_bold: Font = load("res://assets/fonts/BarlowCondensed-BlackItalic.ttf")
var bold_c: Font = load("res://assets/fonts/BarlowCondensed-Bold.ttf")
var semi: Font = load("res://assets/fonts/Barlow-SemiBold.ttf")
var medium: Font = load("res://assets/fonts/Barlow-Medium.ttf")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 2:
		printerr("usage: -- BG_IMAGE OUT_PNG")
		quit(1)
		return
	var root := _banner(a[0])
	var vp := SubViewport.new()
	vp.size = Vector2i(1600, 400)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(vp)
	root.size = Vector2i(1600, 400)
	vp.add_child(root)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(a[1])
	print("saved ", a[1])
	vp.queue_free()
	quit()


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


func _background(path: String, parent: Control) -> void:
	var tex := ImageTexture.create_from_image(Image.load_from_file(path))
	var bg := TextureRect.new()
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	var scale := 0.93
	bg.size = Vector2(tex.get_width(), tex.get_height()) * scale
	# Full-body character on the right, snowman beside it.
	bg.position = Vector2(1210, 200) - Vector2(1320, 547) * scale
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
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
	shade.size = Vector2(1600, 400)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(shade)


func _row(parent: Control, pos: Vector2, separation := 0) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.position = pos
	row.add_theme_constant_override("separation", separation)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	return row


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


func _banner(bg_path: String) -> Control:
	var root := Control.new()
	root.clip_contents = true
	_background(bg_path, root)

	# Holiday logo (crosshair wearing a Santa hat).
	var logo := TextureRect.new()
	logo.texture = load(LOGO)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(64, 78)
	logo.size = Vector2(132, 132)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(logo)

	# Text block beside the logo.
	var eyebrow := _label("RL PROJECTS   ·   CHRISTMAS EDITION", semi, 19, ACCENT, 4)
	eyebrow.position = Vector2(224, 60)
	root.add_child(eyebrow)

	var title_row := _row(root, Vector2(216, 82), 0)
	title_row.add_child(_label("OPEN", display_bold, 118, TEXT, 1))
	title_row.add_child(_label("SHOOTER", display_bold, 118, ACCENT, 1))

	var sub_row := _row(root, Vector2(218, 204), 14)
	sub_row.add_child(_label("WINTER ", display_bold, 48, TEXT, 2))
	sub_row.add_child(_label("WARFARE", display_bold, 48, ACCENT, 2))
	var chip := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.08, 0.78)
	sb.border_color = Color(TEXT.r, TEXT.g, TEXT.b, 0.45)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	chip.add_theme_stylebox_override("panel", sb)
	chip.add_child(_label("v%s" % VERSION, bold_c, 22, TEXT, 1))
	sub_row.add_child(chip)

	var rule := ColorRect.new()
	rule.color = ACCENT
	rule.position = Vector2(224, 282)
	rule.size = Vector2(150, 4)
	root.add_child(rule)

	var tagline := _label("The Christmas edition  ·  Free and open-source LAN shooter", medium, 23, TEXT, 0)
	tagline.position = Vector2(224, 300)
	root.add_child(tagline)

	var platforms := _label("WINDOWS   ·   LINUX   ·   MACOS   ·   ANDROID", semi, 16, MUTED, 4)
	platforms.position = Vector2(224, 340)
	root.add_child(platforms)

	_bar(root, true)
	_bar(root, false)
	return root
