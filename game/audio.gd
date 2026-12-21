extends Node
# Synthesised mono PCM. One mixer's worth of short loops, no downloads.
const RATE=16000
const L=preload("res://game/layout.gd")
const CAP={
	"song":"[Spieluhr • • —]|[Music box • • —]","wrong":"[Spieluhr — • •]|[Music box — • •]",
	"key":"[Schlüssel]|[Key]","ring":"[Telefon]|[Phone]","bell":"[Glocke]|[Bell]",
	"motor":"[Motor im Hof]|[Engine outside]","pipe":"[Metallrohr]|[Pipe]",
	"heavy":"[Schwere Schritte]|[Heavy steps]","buzz":"[Elektrisches Brummen]|[Electrical hum]"}
var draining=false
var waves={}
var random=RandomNumberGenerator.new()
var game
var ambient=[]
var silence=0.0
var passing=27.0
var wall_timer=0.0

func build(owner_game):
	game=owner_game
	random.seed=173
	for k in ["wood","gravel","cloth","heavy","keys","bell","ring","song","wrong","motor","rain","buzz","pipe","washer"]:
		waves[k]=synth(k)
	for p in [Vector3(-10,1,1),Vector3(10,1,10),Vector3(0,2,-7),Vector3(0,2,21)]:
		ambient.append(source("rain",p,-10))
	ambient.append(source("buzz",Vector3(-7.6,4.5,9),-8))
	ambient.append(source("washer",Vector3(5,1.3,-16),-12))
	game.sim.sound.connect(play)
	
func synth(k):
	var wav=AudioStreamWAV.new()
	var length={"song":3.55,"wrong":3.55,"bell":1.1,"ring":1.45,"keys":0.44,"pipe":0.84,"motor":2.4,"rain":2.0,"buzz":1.0,"washer":2.0}.get(k,0.31)
	var count=int(RATE*length)
	var bytes=PackedByteArray()
	bytes.resize(count*2)
	var lo=0.0
	var old=0.0
	for i in range(count):
		var t=float(i)/RATE
		var n=random.randf_range(-1,1)
		lo=0.8*lo+0.2*n
		var h=n-old
		old=n
		var v=0.0
		match k:
			"song","wrong":
				# Mia: paired rising seconds, long falling third, detuned echo.
				var times=[0.0,0.29,0.58,1.44,1.78,2.1,2.54] if k=="song" else [0.0,0.8,1.09,1.44,1.82,2.1,2.54]
				for j in range(7):
					var u=t-times[j]
					if u>=0:
						var f=[587.0,659.0,493.9,440.0,523.25,494.0,293.66][j]
						var x=TAU*f*u
						v+=(sin(x)+sin(2.013*x)*0.22+sin(x*1.006)*0.33)*exp(-u*(2.9 if (j==2 and k=="song") or (j==0 and k=="wrong") or j==6 else 9.0))*0.38
			"bell","pipe":
				var f=TAU*(1175 if k=="bell" else 156)*t
				v=(sin(f)*0.46+sin(2.73*f)*0.24+sin(4.14*f)*0.18)*exp(-5.3*t)
			"ring":
				v=(sin(2650*t)+sin(3490*t))*0.32*maxf(0,sin(t*TAU*1.65))*absf(sin(t*51))
			"keys":
				v=(sin(t*12500)+sin(t*18250)+n)*0.21*exp(-fmod(t,0.085)*59)*exp(-2.2*t)
			"heavy","gravel","wood","cloth":
				var freq={"wood":104,"gravel":174,"cloth":65,"heavy":47}[k]
				var env=exp(-19*t)+0.34*exp(-48*absf(t-0.108))
				v=(sin(TAU*t*(freq-t*96))*0.28+lo*0.56+(0.44*h if k=="gravel" else 0.06*n))*env
				if k=="cloth":
					v*=0.43
			"motor":
				v=(sin(TAU*(110*t-12*t*t))+lo)*sin(t*PI/length)*0.26
			"rain":
				v=lo*0.53+n*0.15+h*0.042
			"washer":
				v=(lo*0.47+sin(t*TAU*63)*0.13)*(0.65+0.32*sin(TAU*t*2.0))
			"buzz":
				v=(sin(100*TAU*t)+sin(150*TAU*t)*0.29)*0.11+n*0.019
		bytes.encode_s16(i*2,roundi(clamp(v*minf(1.0,minf(t,length-t)*250),-1,1)*31000))
	wav.mix_rate=RATE
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.data=bytes
	if k in ["rain","washer","buzz"]:
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_end=count
	return wav

func source(k,pos,db):
	var a=AudioStreamPlayer3D.new()
	add_child(a)
	a.position=pos
	a.stream=waves[k]
	a.unit_size=4
	a.max_distance=42
	a.volume_db=db
	a.set_meta("base",db)
	a.set_meta("cue",k)
	a.play()
	return a

func drain():
	draining=true
	for a in get_children():
		a.stop()
		a.stream=null

func play(k,pos):
	if draining:
		return
	if k=="silence":
		silence=3.0
		return
	if k in CAP and game.ui.timer<0.3:
		game.ui.say(CAP[k],1.3)
	if k=="buzz":
		return
	var a=source(k,pos,0 if k not in ["wood","cloth","gravel"] else -5)
	if k in ["gravel","wood","cloth","keys"]:
		a.pitch_scale=random.randf_range(0.86,1.13)
	a.finished.connect(a.queue_free)

func _physics_process(dt):
	if draining or not game:
		return
	silence-=dt
	passing-=dt
	if passing<=0:
		passing=random.randf_range(35,78)
		play("motor",Vector3(4,1,26))
	wall_timer-=dt
	if wall_timer>0:
		return
	wall_timer=0.15
	var listener=game.eyes if game.eyes.current else game.view
	var ear=listener.global_position
	for a in get_children():
		var hit=listener.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ear,a.position,1))
		var k=a.get_meta("cue")
		a.volume_db=a.get_meta("base")-(10 if hit else 0)
		if k=="buzz" and game.sim.s.incident=="power" and game.sim.s.scene.main and not game.sim.s.isolated:
			a.volume_db+=9
		if silence>0 or (k=="washer" and not game.sim.s.scene.washer):
			a.volume_db=-80
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(0.0001,game.ui.opts.volume*0.01)))
