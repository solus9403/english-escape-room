extends Node3D
const ink="0c162a"
const gold="efbd75"
const mint="6ce3cd"
const white="fff6df"
var ui=CanvasLayer.new()
var hud=Control.new()
var panel=Control.new()
var stack
var font=preload("res://assets/NanumGothic-Bold.ttf")
func setup():
	add_child(ui)
	ui.add_child(hud)
	ui.add_child(panel)
	for v in [hud,panel]:v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func style(c,r=12,m=10):
	var b=StyleBoxFlat.new()
	b.bg_color=Color(c)
	b.set_corner_radius_all(r)
	b.content_margin_left=m+6
	b.content_margin_right=m+6
	b.content_margin_top=m
	b.content_margin_bottom=m
	return b
func label(t,n=26,c=white,parent=null):
	var l=Label.new()
	l.text=t
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",n)
	l.add_theme_color_override("font_color",Color(c))
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	(parent if parent else stack).add_child(l)
	return l
func row(parent=null):
	var h=HBoxContainer.new()
	h.alignment=BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation",10)
	(parent if parent else stack).add_child(h)
	return h
func btn(t,cb,parent=null,col="284960",n=22):
	var b=Button.new()
	b.text=t
	b.add_theme_font_override("font",font)
	b.add_theme_font_size_override("font_size",n)
	for k in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(k,style(col if k=="normal" else "adeeda",10,8))
		b.add_theme_color_override("font_"+("" if k=="normal" else k+"_")+"color",Color(white if k=="normal" and col!=gold and col!="6ce3cd" else ink))
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(cb)
	(parent if parent else stack).add_child(b)
	return b
func field(t,w=160,parent=null):
	var f=LineEdit.new()
	f.text=t
	f.custom_minimum_size.x=w
	f.add_theme_font_override("font",font)
	f.add_theme_font_size_override("font_size",22)
	(parent if parent else stack).add_child(f)
	return f
func place(w,x,y,a=0,b=0):
	w.position=Vector2(x,y)
	w.custom_minimum_size=Vector2(a,b)
	return w
func clear_panel():
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()
func page(t,close=true):
	clear_panel()
	panel.show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var dim=ColorRect.new()
	panel.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color=Color("03071670")
	var center=CenterContainer.new()
	panel.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card=PanelContainer.new()
	center.add_child(card)
	var bg=style("0b1427f5",22,28)
	bg.border_width_top=3
	bg.border_width_bottom=2
	bg.shadow_size=20
	bg.shadow_color=Color("020714a0")
	bg.border_color=Color(mint)
	card.add_theme_stylebox_override("panel",bg)
	stack=VBoxContainer.new()
	card.add_child(stack)
	stack.custom_minimum_size.x=720
	stack.add_theme_constant_override("separation",13)
	var h=row()
	var l=label(t,32,gold,h)
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if close:btn("닫기   ×",resume,h)
func resume():
	panel.hide()
	clear_panel()

func card_image(parent,level,site,w=144):
	var view=TextureRect.new()
	var crop=AtlasTexture.new()
	crop.atlas=preload("res://assets/clues.jpg")
	crop.region=Rect2(site*320,level*200,320,200)
	crop.filter_clip=true
	view.texture=crop
	view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.custom_minimum_size=Vector2(w,w*.625)
	view.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(view)
	return view
