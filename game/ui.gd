extends CanvasLayer

const G=preload("res://game/guests.gd")
const E=preload("res://game/economy.gd")
const Save=preload("res://game/save.gd")
const CREAM="f4e3bf"
const AMBER="ffb35a"
const RED="f36a50"
const MUTED="b1c6bb"
var game
var pane
var stats
var hint
var use
var hand
var toast
var dot
var timer=0.0
var menu="title"
var prev=""
var column
var tape
var ip
var selected_guest=-1
var opts={"en":false,"mouse":2.5,"fov":75,"volume":75,"light":1.0,"flicker":true,"vhs":true,"shake":true}

func t(text):
	var a=str(text).split("|")
	return a[1] if opts.en and a.size()>1 else a[0]

func build(owner_game):
	game=owner_game
	var cf=ConfigFile.new()
	if cf.load("user://settings.cfg")==OK:
		for k in opts:
			opts[k]=cf.get_value("play",k,opts[k])
	tape=ColorRect.new()
	tape.size=Vector2(1280,720)
	tape.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(tape)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type canvas_item;
void fragment(){
 vec2 uv=UV-.5;
 float h=fract(sin(dot(floor(UV*vec2(640.,360.)),vec2(12.98,78.23))+floor(TIME*24.))*43758.545);
 float v=smoothstep(.15,.55,dot(uv,uv));
 COLOR=vec4(vec3(h*.15),.026+h*.043+.035*sin(UV.y*1610.)+v*.45);
}"""
	tape.material=mat
	stats=hud(30,21,920,42,19)
	hint=hud(30,62,1070,60,21)
	hand=hud(870,21,380,43,19)
	hand.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	use=hud(180,405,920,56,22,true)
	dot=hud(620,337,40,44,26,true)
	dot.text="·"
	toast=hud(80,577,1120,112,22,true)
	toast.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	pane=Control.new()
	pane.size=Vector2(1280,720)
	add_child(pane)
	move_child(toast,-1)

func hud(x,y,w,h,sz,center=false):
	var l=Label.new()
	l.position=Vector2(x,y)
	l.size=Vector2(w,h)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if center:
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",Color(CREAM))
	l.add_theme_constant_override("outline_size",7)
	l.add_theme_color_override("font_outline_color",Color("121219cf"))
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func save_settings():
	var cf=ConfigFile.new()
	for k in opts:
		cf.set_value("play",k,opts[k])
	cf.save("user://settings.cfg")

func say(msg,duration=4.5):
	if msg=="" or msg=="✓":
		return
	toast.text=t(msg)
	timer=duration

func rect(x,y,w,h,c):
	var b=ColorRect.new()
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.color=Color(c)
	pane.add_child(b)
	return b

func line(txt,sz=20,col=CREAM):
	var l=Label.new()
	l.text=t(txt)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",Color(col))
	column.add_child(l)
	return l

func style(c):
	var st=StyleBoxFlat.new()
	st.bg_color=Color(c)
	st.content_margin_left=15
	st.content_margin_right=12
	st.content_margin_top=8
	st.content_margin_bottom=8
	return st

func button(title,cb,hot=false,parent=null):
	var b=Button.new()
	b.text=t(title)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_stylebox_override("normal",style("ab3928" if hot else "263337"))
	b.add_theme_stylebox_override("hover",style("bb522f" if hot else "405351"))
	b.add_theme_stylebox_override("pressed",style("63341f"))
	b.add_theme_color_override("font_color",Color(CREAM))
	b.pressed.connect(cb)
	(parent if parent else column).add_child(b)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return b

func row():
	var r=HBoxContainer.new()
	column.add_child(r)
	r.add_theme_constant_override("separation",7)
	return r

func act(txt,a,arg=0,hot=false,parent=null):
	return button(txt,game.send.bind(a,arg),hot,parent)

func clear():
	for c in pane.get_children():
		pane.remove_child(c)
		c.queue_free()

func open(which):
	if menu!=which:
		prev=menu
	menu=which
	clear()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if which=="" else Input.MOUSE_MODE_VISIBLE
	if which=="" or which=="cctv":
		return
	var title=which=="title"
	var x=722 if title else 283
	var w=497 if title else 714
	if not title:
		rect(0,0,1280,720,"05091091")
	rect(x,37,w,646,"11191bf4")
	rect(x,37,w,5,"d65338")
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(x+35,64)
	scroll.size=Vector2(w-70,594)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	pane.add_child(scroll)
	column=VBoxContainer.new()
	column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",9)
	scroll.add_child(column)
	var s=game.sim.s
	var sim=game.sim
	if not title:
		line("L A S T   S T O P      /      %02d    •    %s"%[s.day,clock(s)],15,RED)
	match which:
		"title":
			line("M O T E L     /     R O U T E   1 3                   1997",16,AMBER)
			line("LAST STOP",68,CREAM)
			line("T H E    M O T E L",23,RED)
			line(" ",13)
			button("Neues Spiel|New game",game.new_game.bind(false),true)
			if not Save.read_save().is_empty():
				button("Fortsetzen|Continue",game.resume_save.bind(false))
			if FileAccess.file_exists("user://done"):
				button("Endlosmodus|Endless",game.new_game.bind(true))
				if not Save.read_save(Save.LOOP).is_empty():
					button("Endlos fortsetzen|Resume endless",game.resume_save.bind(true))
			extra(which)
			button("Einstellungen|Settings",open.bind("options"))
			button("Beenden|Quit",game.get_tree().quit)
			line("Kopfhörer empfohlen  /  F11 Vollbild|Headphones recommended  /  F11 Fullscreen",15,MUTED)
		"pause":
			line("Pause|Pause",38)
			button("Weiter|Continue",open.bind(""),true)
			button("Einstellungen|Settings",open.bind("options"))
			extra(which)
			button("Zum Hauptmenü|Main menu",game.reset)
			line("WASD   ·   Shift   ·   Ctrl   ·   E   ·   F   ·   Tab   ·   F11",18,MUTED)
		"options":
			line("Einstellungen|Settings",34)
			button("Sprache   /   Language      "+("English" if opts.en else "Deutsch"),toggle.bind("en"))
			for k in ["mouse","fov","volume","light"]:
				var cfg={"mouse":[0.5,6,0.1,"Maus|Mouse"],"fov":[55,110,1,"FOV"],"volume":[0,100,1,"Lautstärke|Volume"],"light":[0.45,2,0.05,"Helligkeit|Brightness"]}[k]
				var l=line(t(cfg[3])+"    "+str(opts[k]),16)
				var slider=HSlider.new()
				slider.min_value=cfg[0]
				slider.max_value=cfg[1]
				slider.step=cfg[2]
				slider.value=opts[k]
				slider.value_changed.connect(configure.bind(k,l,t(cfg[3])))
				column.add_child(slider)
			var r=row()
			for k in ["vhs","shake","flicker"]:
				button(t({"vhs":"VHS","shake":"Wackeln|Bob","flicker":"Flackern|Flicker"}[k])+("   ✓" if opts[k] else "   –"),toggle.bind(k),false,r)
			button("Zurück|Back",open.bind(prev),true)
		"journal":
			line("Nachtbuch|Night log",34)
			line(objective(s),19,AMBER)
			line("Wäsche %d   /   Waren %d   /   ★ %.2f|Sheets %d   /   Goods %d   /   ★ %.2f"%[s.linen,s.goods,s.stars,s.linen,s.goods,s.stars])
			line("West 01–08     •     Ost 09–16     •     Büro links     •     Wäsche rechts|West 01–08   •   East 09–16   •   Office left   •   Laundry right",16,MUTED)
			for g in s.guests:
				if g.room and g.state in ["stay","to_room"]:
					line("%02d    %s    /    %s"%[g.room,g.name,t(G.BAGS[g.bag])],18)
			for m in s.archive+s.log:
				line(t(m),17,MUTED)
		"guest":
			var g=sim.waiting()
			if g.is_empty() or g.state!="wait":
				open("")
				return
			selected_guest=g.id
			line("MELDESCHEIN    /    %03d|CHECK-IN    /    %03d"%[g.id+1,g.id+1],18,AMBER)
			line(g.name,34)
			line(t("Gepäck   |Bag   ")+t(G.BAGS[g.bag])+"     •     "+str(g.budget)+" €    /    "+str(g.duration)+" s")
			line(t("Zimmerpreis   |Room rate   ")+str(E.room_rate(s))+" €")
			if not g.checked:
				act("Buchung prüfen|Check reservation","inspect",g.id,true)
			else:
				if g.clone:
					line("01  /  Zweitschlüssel angefragt. Kein zweiter Beleg.|01  /  Spare key requested. No second receipt.",19,RED)
					act("Zweitschlüssel aushändigen|Hand over duplicate","spare",g.id)
				elif not g.paid:
					act("Zahlung annehmen|Take payment","pay",g.id,true)
				elif sim.key(game.pid()) is int:
					act("Schlüssel übergeben|Hand over key","give",g.id,true)
				else:
					line("Bezahlt. Nimm einen Schlüssel vom Brett hinter dem Tresen.|Paid. Take a key from the rack behind the desk.",19,AMBER)
				act("Abweisen|Refuse","deny",g.id)
		"keys":
			line("Zimmerschlüssel|Room keys",31)
			act("Brett entsperren|Unlock rack" if s.locked else "Brett abschließen|Lock rack","toggle")
			var r
			for i in range(1,17):
				if i%4==1:
					r=row()
				var st=s.rooms[i]
				var status=t({"free":"frei|free","held":"reserv.|held","full":"belegt|taken","dirty":"putzen|dirty","closed":"zu|shut","broken":"defekt|repair"}[st])
				var b=act("%02d   %s"%[i,status],"take",i,st=="free",r)
				b.disabled=st!="free" or s.locked
			act("Ablegen|Put back","return")
		"stock":
			line("Lager|Store",32)
			act("+10  Wäsche     −20 €|+10  Linen     −20 €","sheets")
			act("+10  Waren     −32 €|+10  Goods     −32 €","stock")
			act("Ablegen|Put back","return")
		"ledger","morning":
			line("Morgenbilanz|Morning report" if which=="morning" else "Kassenbuch|Ledger",32)
			line("%d €   /   500.000 €      ★ %.2f"%[s.cash,s.stars],25,AMBER)
			line(t("Umsatz  |Sales  ")+"+%d €      "%s.income+t("Kosten  |Costs  ")+"−%d €      "%s.cost+t("Rücklage  |Reserve  ")+"%d €"%s.reserve,18)
			if which=="ledger":
				act(t("Preis ändern     |Change price     ")+str(E.room_rate(s))+" €","rate")
				extra(which)
				if sim.can_skip():
					act("Bis zum Morgen abrechnen|Close the night","skip",0,true)
			else:
				line(t("Noch %d Nächte|%d nights left"%[max(0,14-s.day),max(0,14-s.day)]),17,MUTED)
				if s.archive:
					line(s.archive[-1],17,RED)
				var r
				var j=0
				for k in E.COST:
					if j%2==0:
						r=row()
					var b=act(t(E.NAMES[k])+"    "+("✓" if k in s.up else "−%d €"%E.COST[k]),"buy",k,false,r)
					b.disabled=k in s.up or s.cash<E.COST[k] or (k=="wing" and "closed" not in s.rooms)
					j+=1
				act("Nächste Schicht|Next shift","next",0,true)
		_:
			extra(which)
	if which not in ["title","pause","morning","options","final","ending"]:
		button("Zurück     /     Esc|Back     /     Esc",open.bind(""))

func extra(_which):
	pass

func toggle(k):
	opts[k]=not opts[k]
	save_settings()
	open("options")

func configure(v,k,l,title):
	opts[k]=v
	l.text=title+"    "+str(v)
	save_settings()

func clock(s):
	var m=int(s.t*480.0/720.0)+1320
	return "%02d:%02d"%[int(m/60.0)%24,m%60]

func objective(s):
	match s.phase:
		"car": return "E    Aussteigen   /   Die letzte Nachricht von Mia ist drei Wochen alt.|E    Get out   /   Mia last called three weeks ago."
		"dark": return "Rezeption   /   Lichtschalter rechts am Eingang|Reception   /   Light switch on the right of the entrance"
		"call": return "Telefon am Tresen abheben|Answer the phone at the desk"
	if s.phone!="":
		return "Das Telefon klingelt|The phone is ringing"
	var w=game.sim.waiting()
	if w:
		if w.clone:
			return "Zimmer 01 prüfen   /   Telefon, Kameras oder Gästebuch|Verify room 01   /   Phone, cameras or register"
		if w.state!="wait":
			return "Ankunft am Parkplatz|Arrival in the car park"
		if w.paid and game.sim.key(game.pid()) is int:
			return "Schlüssel am Tresen übergeben|Hand over the key at the front desk"
		if "free" not in s.rooms and "held" not in s.rooms:
			if game.sim.key(game.pid())=="linen":
				return "Zimmer %02d   /   Tür öffnen, dann Bett beziehen|Room %02d   /   Open the door, then change sheets"%[s.rooms.find("dirty"),s.rooms.find("dirty")]
			return "Wäscherei rechts   /   Frische Wäsche holen|Laundry on the right   /   Pick up fresh sheets"
		if w.paid:
			return "Schlüsselbrett hinter dem Tresen|Key board behind the desk"
		return "Gast am Tresen ansprechen|Talk to the guest at the desk"
	if game.sim.can_skip():
		return "Kassenbuch   /   Schicht abschließen|Ledger   /   Close the shift"
	return "Tab    Nachtbuch   /   Auf den nächsten Anruf warten|Tab    Log   /   Wait for the next call"

func update(s,dt,target):
	timer-=dt
	toast.visible=timer>0 and menu in ["","cctv"]
	tape.visible=opts.vhs
	for l in [stats,hint,use,hand,dot]:
		l.visible=menu in ["","cctv"]
	if not stats.visible:
		return
	stats.text=t("NACHT  |NIGHT  ")+"%02d    /    %s      •      %d €      ★ %.1f"%[s.day,clock(s),s.cash,s.stars]
	hint.text=t(objective(s))
	var item=game.sim.key(game.pid())
	hand.text=t("Wäsche|Linen") if item=="linen" else ("# %02d"%item if item is int else "TAB    /    "+t("Journal|Log"))
	use.text=""
	if target!="":
		use.text="[ E ]   "+game.world.targets[target][2 if opts.en else 1]
	if menu=="cctv":
		hint.text="CAM  %02d   /   E →      ESC ×"%(game.cam_index+1)
		use.text=""
		dot.visible=false
