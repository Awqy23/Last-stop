extends RefCounted

const L = preload("res://game/layout.gd")
const NAMES = ["Anton Kern","Rita Wolf","Samir Haas","Marie Hofer","Toni Licht","Jules Kehl","Oskar May","Leni Katz","Noah Eder","Anita Roth","Felix Koch","Liv Berg","Hana Beck","Leo Sturm","Mara Baer","Adam Fink","Eli Moss","Helena Bach","Ida Kern","Julian Fuchs"]
const BAGS = ["Rot|Red","Gelb|Yellow","Grün|Green","Blau|Blue","Schwarz|Black"]

static func make(i,day,budget):
	var id = (i+(day-1)*3)%NAMES.size()
	var lane = [-4.7,4.7,-1.7,7.8,-7.8,1.65][i%6]
	return {"id":i,"name":NAMES[id],"look":id,"bag":id%5,"budget":budget,
		"state":"drive","room":0,"wait":0.0,"duration":740 if day==1 or i==0 else 165+30*(id%3),
		"pos":Vector3(lane,0,31),"car":Vector3(lane,0,31),"yaw":0.0,"route":[Vector3(lane,0,13.7)],
		"left":0.0,"clone":false,"paid":0,"checked":false,"served":false}

static func assign(g,n,kiosk=false):
	g.room=n
	g.state="to_room"
	g.route=L.path_to(n)
	if kiosk:
		g.route=[Vector3(2.53,0,-12.1),Vector3(0,0,-10.65)]+g.route
	g.left=g.duration

static func checkout(g):
	g.state="leaving"
	g.route=[L.hall(g.room),Vector3(10.47*L.side(g.room),0,L.hall(g.room).z),Vector3(10.47*L.side(g.room),0,9),Vector3(g.car.x,0,g.car.z-2.6),g.car]

# Only one transition per end of route. Financial mutations belong to the simulation.
static func move(g,dt):
	if g.route.is_empty():
		return ""
	var driving = g.state in ["drive","away"]
	var target = g.route[0]
	var d = target-g.pos
	if d.length()>0.01:
		g.yaw=atan2(d.x,d.z)
	g.pos=g.pos.move_toward(target,dt*(8.0 if driving else 2.45))
	if driving:
		g.car=g.pos
	if g.pos!=target:
		return ""
	g.route.pop_front()
	if not g.route.is_empty():
		return ""
	match g.state:
		"drive":
			g.state="walk"
			g.pos+=Vector3(1.26,0,-1.7)
			g.route=[Vector3(0,0,4),Vector3(0,0,-8),L.DESK]
		"walk":
			g.state="wait"
			g.yaw=PI
			return "bell"
		"to_room":
			g.state="stay"
			g.yaw=-PI/2*L.side(g.room)
			return "arrived"
		"leaving":
			g.state="away"
			g.route=[Vector3(g.car.x,0,32)]
		"away":
			g.state="gone"
	return ""
