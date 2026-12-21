extends Node

const PORT=27413
const L=preload("res://game/layout.gd")
var game
var mode="offline"
var peer
var remote={}
var timer=0.0
var seq=0
var last_seq=-1
var last_day=0
var pending=false
var control=true

func setup(g):
	game=g
	multiplayer.connected_to_server.connect(connected)
	multiplayer.connection_failed.connect(lost)
	multiplayer.server_disconnected.connect(lost)
	multiplayer.peer_disconnected.connect(left)
	game.sim.sound.connect(relay)

func id():
	return multiplayer.get_unique_id() if mode=="client" else 1

func host():
	if mode!="offline":
		return false
	peer=ENetMultiplayerPeer.new()
	if peer.create_server(PORT,3)!=OK:
		game.ui.say("Port belegt|Port busy")
		return false
	multiplayer.multiplayer_peer=peer
	mode="host"
	seq=0
	return true

func join(ip):
	if mode!="offline" or not ip.is_valid_ip_address():
		return false
	peer=ENetMultiplayerPeer.new()
	if peer.create_client(ip,PORT)!=OK:
		return false
	mode="joining"
	last_seq=-1
	last_day=0
	multiplayer.multiplayer_peer=peer
	return true

func connected():
	mode="client"
	game.ui.say("Verbunden|Connected")

func stop():
	if mode!="offline":
		mode="offline"
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
		if peer:
			peer.close()
	for p in remote.values():
		p.queue_free()
	remote.clear()
	pending=false

func lost():
	if mode in ["joining","client"]:
		stop()
		game.reset()
		game.ui.say("Verbindung beendet|Disconnected")

func left(who):
	if mode=="host":
		game.sim.release(who)

func relay(cue,pos):
	if mode=="host" and multiplayer.get_peers().size():
		heard.rpc(cue,pos)

@rpc("authority","call_remote","unreliable")
func heard(cue,pos):
	game.sound.play(cue,pos)

func sync(dt):
	if mode not in ["host","client"]:
		return
	timer-=dt
	if timer>0:
		return
	timer=0.094
	if mode=="host":
		seq+=1
		if multiplayer.get_peers().size():
			snapshot.rpc(seq,game.sim.s,game.sim.people)
	elif game.active:
		pose.rpc_id(1,game.body.position,game.body.rotation.y,game.crouch,game.body.velocity.length()>0.5)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func pose(pos:Vector3,yaw:float,quiet:bool,moving:bool):
	if mode!="host" or not pos.is_finite() or not is_finite(yaw):
		return
	var who=multiplayer.get_remote_sender_id()
	if absf(pos.x)>23 or absf(pos.z)>36 or pos.y< -5 or pos.y>4:
		return
	game.sim.people[who]={"pos":pos,"yaw":yaw,"quiet":quiet,"moving":moving}

@rpc("authority","call_remote","unreliable",2)
func snapshot(serial:int,state:Dictionary,players:Dictionary):
	if mode!="client" or serial<=last_seq:
		return
	last_seq=serial
	var old=game.sim.s
	game.sim.s=state
	game.sim.people=players
	if not game.active:
		game.activate()
		game.body.position=Vector3(3.0,0.12,18.3)
	elif not state.log.is_empty() and state.log!=old.log:
		game.ui.say(state.log[0])
	game.sync_phase()
	if state.phase=="morning" and (old.cash!=state.cash or old.up!=state.up):
		game.ui.open("morning")
	last_day=state.day

func render(dt):
	var me=id()
	for who in game.sim.people:
		if who==me:
			continue
		var p=game.sim.people[who]
		if not remote.has(who):
			remote[who]=game.world.figure(who%6)
			remote[who].position=p.pos
		var node=remote[who]
		node.position=node.position.lerp(p.pos,minf(1,dt*15))
		node.rotation.y=p.yaw+PI
		node.visible=who not in game.sim.s.scene.hidden
		game.world.stride(node,game.world.world_time,p.moving)
	for who in remote.keys():
		if who not in game.sim.people or who==me:
			remote[who].queue_free()
			remote.erase(who)

func request(a,arg):
	if pending:
		return
	pending=true
	submit.rpc_id(1,game.sim.s.day,a,arg)

const OBJECTS={
	"take":"keys","toggle":"keys","audit":"keys","inspect":"guest","pay":"guest","deny":"guest","give":"guest","spare":"guest",
	"stock":"stock","sheets":"stock","isolate":"fuse","reset":"fuse","open13":"door13","listen":"door13","false_knock":"mia",
	"deal":"ledger","risk":"ledger","stop":"ledger","rate":"ledger","skip":"ledger"}
func allowed(who,a,arg):
	if not game.sim.people.has(who) or a in ["choose","next","buy","skip","exit"]:
		return false
	if not (arg is int):
		return false
	var key=OBJECTS.get(a,a)
	if a in ["door","bed"]:
		if arg<1 or arg>16:
			return false
		key=a+str(arg)
	var p=game.sim.people[who].pos+Vector3.UP
	var targets=game.world.targets
	if a=="return":
		return true
	if a=="bell" and p.distance_to(targets.camera[0])<4:
		return true
	if key=="door13" and p.distance_to(targets.back13[0])<4:
		return true
	return key in targets and p.distance_to(targets[key][0])<4.2

@rpc("any_peer","call_remote","reliable")
func submit(day:int,a:String,arg):
	if mode!="host":
		return
	var who=multiplayer.get_remote_sender_id()
	var result="Außer Reichweite oder nur Host|Out of reach or host only"
	if day==game.sim.s.day and allowed(who,a,arg):
		result=game.sim.command(a,who,arg)
	seq+=1
	receipt.rpc_id(who,seq,a,result,game.sim.s,game.sim.people)

@rpc("authority","call_remote","reliable")
func receipt(serial,a,result,state,players):
	snapshot(serial,state,players)
	pending=false
	game.after(a,result)
