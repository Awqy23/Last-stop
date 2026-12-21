extends RefCounted

const START = Vector3(1,0,20)
const DESK = Vector3(0,0,-12.1)
const BOARD = Vector3(-1,1.55,-16.7)
const LOCKER = Vector3(6,0,-15)
const FUSE = Vector3(9.8,0,-8.6)
const EAST = Vector3(11,0,6)

static func side(n):
	return -1 if n<=8 else 1

static func row(n):
	return -10.0+4.0*((n-1)%8)

static func door(n):
	return Vector3(13.0*side(n),0,row(n)-0.93)

static func room(n):
	return Vector3(15.7*side(n),0,row(n)-0.83)

static func hall(n):
	return Vector3(11.45*side(n),0,row(n)-0.93)

static func in_room(p):
	if absf(p.x)<12.95 or p.z< -12 or p.z>=20:
		return 0
	return 1+int((p.z+12)/4)+(8 if p.x>0 else 0)

static func path_to(n):
	return [Vector3(0,0,-8),Vector3(side(n)*10.4,0,-7.3),hall(n),room(n)]
