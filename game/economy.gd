extends RefCounted

const COST = {"beds":190,"shop":140,"camera":160,"parking":280,"diner":420,"power":350,"maid":650,"clerk":850,"wing":900}
const NAMES = {"beds":"Federbetten|Bedding","shop":"Kiosk|Kiosk","camera":"Flurkameras|Hall cameras","parking":"Busparkplatz|Bus bay","diner":"Diner|Diner","power":"Notstrom|Generator","maid":"Reinigung|Cleaner","clerk":"Empfang|Receptionist","wing":"2 Zimmer|2 rooms"}
const RATES = [80,120,180,240]
const STOCK = 32
const LINEN = 20

static func budget(s):
	return 105+int((s.stars-3)*45)+int(s.up.has("beds"))*55+int(s.day/3.0)*15

static func room_rate(s):
	return RATES[s.rate]

static func book(s,amount):
	s.cash+=amount
	if amount>0:
		s.income+=amount
	else:
		s.cost-=amount

static func buy(s,key):
	if not COST.has(key) or s.cash<COST[key] or s.up.has(key):
		return false
	if key=="wing":
		var found=0
		for i in range(1,17):
			if s.rooms[i]=="closed":
				s.rooms[i]="free"
				found+=1
				if found==2:
					break
		if not found:
			return false
	else:
		s.up.append(key)
		if key=="shop":
			s.goods+=8
	book(s,-COST[key])
	return true

static func upkeep(s):
	return 38+int(s.up.has("maid"))*130+int(s.up.has("clerk"))*170+int(s.up.has("diner"))*50

static func rating(s,delta):
	s.stars=clampf(s.stars+delta,1,5)
