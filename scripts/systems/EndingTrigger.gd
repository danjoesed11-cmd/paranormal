extends Area3D

var _fired := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _fired or not body.is_in_group("player"):
		return
	_fired = true
	_show_ending()

func _show_ending() -> void:
	var notes := GameState.collected_notes.size()
	var sanity := SanityManager.sanity

	var title: String
	var body_text: String

	if sanity >= 50.0 and notes >= 4:
		title = "YOU ESCAPED"
		body_text = "You never stopped looking for the way out.\nThe spirits watched you go, disappointed.\nSome doors, once opened, stay open.\nBut you are still you.\n\nFor now."
	elif sanity < 25.0:
		title = "CONSUMED"
		body_text = "They found what they were looking for inside you.\nYour body walks out of the building.\nIt waves to a neighbour.\nIt smiles.\n\nBut you are not in it anymore."
	else:
		title = "SURRENDER"
		body_text = "You survived.\nBut something stayed with you.\nIn quiet moments you hear them still —\nsomething that sounds almost like your name,\nspoken in a voice that almost sounds like yours."

	var ol := CanvasLayer.new()
	ol.layer = 60
	get_tree().root.add_child(ol)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0)
	ol.add_child(bg)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	ol.add_child(cc)

	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(900, 0)
	cc.add_child(vb)

	var lbl_title := Label.new()
	lbl_title.text = title
	lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_title.add_theme_font_size_override("font_size", 64)
	lbl_title.add_theme_color_override("font_color", Color(0.9, 0.15, 0.1))
	lbl_title.modulate.a = 0.0
	vb.add_child(lbl_title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 48)
	vb.add_child(spacer)

	var lbl_body := Label.new()
	lbl_body.text = body_text
	lbl_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_body.add_theme_font_size_override("font_size", 28)
	lbl_body.add_theme_color_override("font_color", Color(0.82, 0.78, 0.82))
	lbl_body.modulate.a = 0.0
	vb.add_child(lbl_body)

	var t := bg.create_tween()
	t.tween_property(bg, "color:a", 1.0, 1.2)
	t.tween_interval(0.4)
	t.tween_property(lbl_title, "modulate:a", 1.0, 1.0)
	t.tween_interval(0.6)
	t.tween_property(lbl_body, "modulate:a", 1.0, 1.5)
	t.tween_interval(6.0)
	t.tween_callback(func() -> void:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		ol.queue_free()
		get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
	)
