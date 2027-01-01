extends RefCounted
## BASALT 07 · Marszubringer für kurze Strecken zwischen Förderplatz und Umschlaghof.
## Meter, Y hoch, Bug -Z. Die Rampe steht in Ladeposition.
const R := Color("d86628")
const O := Color("f0882c")
const D := Color("20292d")
const G := Color("39454a")
const M := Color("687476")
const L := Color("c5c0a9")
const H := Color("e6dcc0")
const B := Color("763d2b")
const A := Color("67ddd9")
const F := -6.32
const S := .6875
# Gemeinsames Binärraster für deckungsgleiche Kontaktflächen. Alle Baumaße
# einschließlich der Rohranschlüsse verwenden dieselbe Längeneinheit.
const U := 1000.0/1024.0
const SCHRITT := 1.0/2048.0

func _mass(x: float) -> float:
	return snappedf(x*U,SCHRITT)

func _ort(x: float,y: float,z: float) -> Vector3:
	return Vector3(_mass(x),_mass(y),_mass(z))

var w: Neubau
var nummer := 0
var glas: StandardMaterial3D
var lampe: StandardMaterial3D
var diode: StandardMaterial3D
var metall: Material

func namen() -> Dictionary:
	return {"basalt": "Basalt · Montageblech", "bs_sicht": "Basalt · Verbundglas", "bs_schub": "Basalt · Hubaggregat", "bs_tank": "Basalt · Brennstoffzelle"}

func _id(tag: String) -> String:
	nummer+=1
	return tag+"_%04d"%nummer

func _b(tag: String, x: float,y: float,z: float, dx: float,dy: float,dz: float, farbe: Color, mat: Material=null, name_: String="") -> String:
	var id := name_ if name_!="" else _id(tag)
	w.block(id,Neubau.grenzen(_ort(x-dx/2,y-dy/2,z-dz/2),_ort(x+dx/2,y+dy/2,z+dz/2)),farbe,"#haut",_mass(minf(.022,minf(dx,minf(dy,dz))*.16)),true,"basalt",mat)
	return id

# Zweimal derselbe Querschnitt mit zwei unabhängig geneigten Stirnflächen.
func _strang(tag: String, profil: Array, z0: float,z1: float,farbe: Color,k0:=0.0,k1:=0.0,mat: Material=null,wurzel:=false) -> String:
	var a:=PackedVector3Array()
	var b:=PackedVector3Array()
	for q: Vector2 in profil:
		a.append(_ort(q.x,q.y,z0) + Vector3.BACK*k0*_mass(q.y))
		b.append(_ort(q.x,q.y,z1) + Vector3.BACK*k1*_mass(q.y))
	var id:=_id(tag)
	w.ringplatte(id,a,b,farbe,"#haut",mat,wurzel)
	return id

func _rechteck(x0: float,x1: float,y0: float,y1: float) -> Array:
	return [Vector2(x0,y0),Vector2(x1,y0),Vector2(x1,y1),Vector2(x0,y1)]

func _stirn(x0: float,x1: float,y0: float,y1: float,farbe: Color,fenster:=false,vor:=0.0,dick:=.18) -> void:
	_strang("bs_sicht" if fenster else "bug",_rechteck(x0,x1,y0,y1),F-vor,F-vor+dick,farbe,S,S,glas if fenster else null)

func _rumpf() -> void:
	# Fuß- und Schulterfasen laufen von der geneigten Front bis zur Laderampe durch.
	var grenzen: Array[float]=[F,-3.88,-2.14,-1.80,-.12,1.64,3.40,5.20]
	for i in grenzen.size()-1:
		var a:=grenzen[i]
		var b:=grenzen[i+1]
		var k:=S if i==0 else 0.0
		_strang("kiel",_rechteck(-1.82,1.82,-.18,0),a,b,G,k,0,null,i==3)
		_strang("dach",_rechteck(-1.82,1.82,3.2,3.38),a,b,M if i%2 else L,k)
		for s: float in [-1,1]:
			var fuss: Array=[Vector2(1.82*s,0),Vector2(1.82*s,-.18),Vector2(2.68*s,.68),Vector2(2.5*s,.68)]
			_strang("knie",fuss,a,b,B if i==2 else G,k)
			var schulter: Array=[Vector2(2.5*s,2.52),Vector2(2.68*s,2.52),Vector2(1.82*s,3.38),Vector2(1.82*s,3.2)]
			_strang("schulter",schulter,a,b,R if i in [1,2,6] else M,k)
			var profil:=_rechteck(2.5*s,2.68*s,.68,2.52)
			if i==0:
				# Seitenscheiben greifen ohne überstehenden Kasten an die Frontwangen an.
				_strang("pfosten",profil,a,a+.18,D,S,S)
				_strang("bs_sicht",profil,a+.18,b,H,S,0,glas)
			else:
				_strang("seite",profil,a,b,L if i%2 else M,k)
	# Die Vorderkante der Kanzel folgt exakt z = F + S*y.
	for s: float in [-1,1]:
		_strang("bugkeil",[Vector2(s*1.82,0),Vector2(s*2.50,.68),Vector2(s*2.50,.84),Vector2(s*1.82,.84)],F,F+.18,R,S,S)
		_stirn(1.82*s,2.5*s,.84,2.52,D,true)
		# Trapez über dem Eckfenster mit abgeflachter Dachkante.
		_strang("sturz",[Vector2(s*1.82,2.52),Vector2(s*2.5,2.52),Vector2(s*2.16,2.86),Vector2(s*1.82,2.86)],F,F+.18,D,S,S)
		var dreieck: Array[Vector2]=[Vector2(s*1.82,2.86),Vector2(s*2.16,2.86),Vector2(s*1.82,3.2)]
		var mitte:=(dreieck[0]+dreieck[1]+dreieck[2])/3
		for j in 3:
			var u:=dreieck[j]
			_strang("eck", [u,u.lerp(dreieck[(j+1)%3],.5),mitte,u.lerp(dreieck[(j+2)%3],.5)],F,F+.18,D,S,S)
		_stirn(.064*s,1.67*s,.84,2.98,H,true)
		_stirn(1.67*s,1.82*s,.84,2.98,D)
		_stirn(.064*s,1.82*s,0,.84,G)
		_stirn(.064*s,1.82*s,2.98,3.2,R)
		_stirn(.14*s,1.74*s,.12,.66,R,false,.105,.105)
		_stirn(.24*s,.92*s,.24,.52,D,false,.175,.07)
		_stirn(.3*s,.86*s,.29,.45,H,false,.19,.015)
		for j in 5:
			var x:=1.04+j*.122
			_stirn(s*x,s*(x+.061),.22,.55,G,false,.15,.045)
	_stirn(-.064,.064,0,3.2,D)
	# Wartungsdeck mit eingelassenen Filtern zwischen erhöhten Schutzleisten.
	for s: float in [-1,1]:
		_b("dachgurt",s*1.57,3.47,.62,.24,.18,8.74,D)
		for i in 5:
			var z: float=-2.89+1.74*i
			_b("deckel",s*.86,3.435,z,1.08,.11,1.59,[R,L,G,M,L][i])
			for j in 2:
				_b("riegel",s*1.26,3.535,z-.48+j*.96,.17,.09,.26,D)
			if i in [0,2,3]:
				_b("schacht",s*.77,3.52,z,.71,.06,1.18,D)
				for j in 7:
					_b("lamelle",s*.77,3.595,z-.48+.16*j,.66,.09,.072,M if i!=0 else O)
		for i in 4:
			var z: float=-.89+1.72*i
			_strang("schulterplatte",[Vector2(2.58*s,2.62),Vector2(2.68*s,2.72),Vector2(2.08*s,3.32),Vector2(1.98*s,3.22)],z-.79,z+.79,L if i in [0,3] else G)
			for j in 4:
				var u:=z-.54+.36*j
				_strang("kuehlrippe",[Vector2(2.57*s,2.83),Vector2(2.65*s,2.91),Vector2(2.25*s,3.31),Vector2(2.17*s,3.23)],u-.056,u+.056,R if i==3 else M)
		_b("seitenband",s*2.745,1.59,-3,.13,1.72,1.66,R)
		_b("kennung",s*2.845,1.72,-3,.07,1.05,1.37,D)
		_nummer(s,2.88,1.72,-3)
		_b("bugschutz",s*2.865,.87,-3,.11,.21,1.58,G)
	_b("dachfirst",0,3.5,.58,.46,.24,8.73,G)
	for z: float in [-3.43,-1.91,.1,2.25,4.52]:
		_b("dachschloss",0,3.66,z,.56,.08,.23,O)
	_b("dachkasten",0,3.76,3.74,1.44,.28,1.08,L)
	_b("warnlicht",0,3.95,3.74,.81,.10,.46,O,lampe)

func _nummer(s: float,x: float,y: float,z: float) -> void:
	# Aufgesetzte Blechziffern 07
	for i in 2:
		var u:=z+s*(.29-i*.58)
		for j in ([-1,1] if i==0 else [1]):
			_b("ziffer",s*(x+.012),y+.34*j,u,.024,.10,.46,H,metall)
		for j in ([-1,1] if i==0 else [-1]):
			_b("ziffer",s*(x+.012),y-.05*i,u+s*j*.18,.024,.58+.1*i,.10,H,metall)

# Achtkantige Motorgehäuse. Die Düsenschürzen sind offene Ringe aus
# aneinanderstoßenden Segmenten mit eigener Innen- und Außenfläche.
func _ring(x: float,y: float,z: float,z2: float,r: float,r2: float,breite: float,col: Color) -> void:
	for j in 16:
		var a:=PackedVector3Array()
		var b:=PackedVector3Array()
		for q: Vector2 in [Vector2(j,0),Vector2(j+1,0),Vector2(j+1,breite),Vector2(j,breite)]:
			var u:=Vector2.from_angle(q.x*TAU/16.0+PI/16).snapped(Vector2.ONE/128.0)
			a.append(_ort(x,y,z)+Vector3(u.x,u.y,0)*_mass(r-q.y))
			b.append(_ort(x,y,z2)+Vector3(u.x,u.y,0)*_mass(r2-q.y))
		w.ringplatte(_id("duesenring"),a,b,M if j%4==0 else col)

func _gondel(s: float) -> void:
	var x:=4.02*s
	var tag:="bb" if s<0 else "sb"
	for z: float in [-1.23,1.10,3.98]:
		_b("lager",s*2.88,1.56,z,.40,1.14,.68,G)
		_b("lagersteg",s*2.88,2.18,z,.34,.10,.53,O)
		_b("lagersteg",s*2.88,.94,z,.34,.10,.53,O)
	var k: Array[float]=[-2.08,-1.62,-.54,.12,1.95,2.37,3.8,4.52]
	for i in k.size()-1:
		var a:=k[i]
		var b:=k[i+1]
		var col: Color=[D,R,L,G,D,R,M][i]
		var l:=b-a
		var m:=(a+b)*.5
		_b("gehaeuse",x,1.56,m,1.88,1.18,l,col)
		for j: float in [-1,1]:
			var y:=1.56+.59*j
			_strang("guss",[Vector2(x-.94,y),Vector2(x+.94,y),Vector2(x+.60,y+.44*j),Vector2(x-.60,y+.44*j)],a,b,col)
		if i in [0,2,4,6]:
			_b("manschette",x+s*.997,1.56,m,.114,1.28,l*.83,D)
			_b("schelle",x+s*1.086,1.56,m,.064,1.09,l*.48,O)
		else:
			_b("lufteinlass",x+s*.97,1.56,m,.06,.82,l-.16,D)
			for j in 5:
				_b("leitblech",x+s*1.06,1.25+.155*j,m,.12,.064,l-.24,M)
	# Die Hubstufe und ihre ausziehbare Brennstoffkassette sitzen auf dem Rücken.
	var quelle:="reserve_"+tag
	var stufe:="hub_"+tag
	_b("tank",x,2.84,-.86,1.12,.50,1.88,R,null,quelle)
	_b("verdichter",x,2.88,3.24,1.12,.58,2.22,M,null,stufe)
	for j: float in [-1,1]:
		_b("schutzgurt",x+.46*j,3.14,-.86,.13,.1,1.85,G)
		_b("rahmen",x+.46*j,3.225,3.24,.15,.11,2.02,D)
	_b("einlass",x,3.21,3.24,.74,.08,1.86,D)
	for j in 9:
		_b("kieme",x,3.30,2.48+.19*j,.68,.10,.083,L)
	for j: float in [-1,1]:
		_b("schutzprofil",x+j*.48,2.7,1.105,.18,.22,1.91,G)
		_b("kennung",x+j*.48,2.84,1.105,.12,.06,1.84,O)
	w.dinge["technik|"+quelle]=w.bauteil(quelle)
	w.dinge["technik|"+stufe]=w.bauteil(stufe)
	w.geraet({"n":quelle,"steht":quelle,"t":"Brennstoffkassette "+tag,"gibt":{"sprit":quelle}})
	w.geraet({"n":stufe,"steht":stufe,"t":"Hubaggregat "+tag,"braucht":{"sprit":stufe}})
	var start:=_ort(x,2.87,.08)
	var ende:=_ort(x,2.87,2.13)
	w.netzanschluss(quelle,quelle,start)
	w.netzanschluss(stufe,stufe,ende)
	w.rohrweg("zulauf_"+tag,"sprit",quelle,stufe,PackedVector3Array([start,ende]),"#haut",.113,.019)
	# Vorne Staubabscheider, hinten gestaffelte Schubdüse, unten Schubumlenkung.
	_ring(x,1.56,-2.08,-2.43,.93,.84,.15,G)
	_ring(x,1.56,-2.43,-2.56,.84,.85,.15,O)
	for j in 7:
		var h:=.157*(j-3)
		_b("filter",x,1.56+h,-2.20,2*sqrt(.60*.60-h*h),.083,.24,M)
	_ring(x,1.56,4.52,4.81,.94,.85,.15,D)
	_ring(x,1.56,4.81,5.04,.85,.86,.15,R)
	_ring(x,1.56,5.04,5.72,.86,1.02,.15,G)
	_ring(x,1.56,4.52,4.94,.60,.51,.092,M)
	_ring(x,1.56,4.94,5.12,.51,.50,.092,B)
	_b("deflektor",x,.375,2.33,1.2,.31,3.24,G)
	for j in 8:
		_b("schubklappe",x,.116,1.04+j*.36,1.10,.208,.184,M if j%3 else R)
	_b("buglicht",x,1.56,-2.365,.29,.26,.09,H,lampe)

func _landung(s: float) -> void:
	# Breit gespreizte Fersen und austauschbare staubfeste Sohlen.
	for z: float in [-3.23,3.32]:
		_b("lastplatte",s*1.46,-.275,z,.72,.19,1.50,D)
		_strang("federbein",[Vector2(1.14*s,-.37),Vector2(1.78*s,-.37),Vector2(2.46*s,-1.02),Vector2(1.97*s,-1.02)],z-.46,z+.46,M)
		for f: float in [-1,1]:
			_strang("daempfer",[Vector2(1.27*s,-.37),Vector2(1.63*s,-.37),Vector2(2.36*s,-1.02),Vector2(2.08*s,-1.02)],z+f*.53-.07,z+f*.53+.07,O)
		_b("schuh",s*2.23,-1.135,z,1.19,.23,1.95,G)
		_b("sohle",s*2.23,-1.31,z,1.32,.12,2.10,D)
		for j in 4:
			_b("bolzen",s*2.86,-1.13,z-.63+.42*j,.07,.092,.13,L)
	_b("kiel",s*.76,-.34,.1,.38,.32,9.78,G)
	for j in 5:
		_b("kielschoner",s*.76,-.58,-3.78+j*1.94,.48,.16,1.72,M)

func _rampe() -> void:
	# Rechteckige, bündige Ladeöffnung. Die Abrollfläche liegt am Ende auf der Sohlenhöhe.
	for s: float in [-1,1]:
		_strang("torrahmen",[Vector2(1.54*s,0),Vector2(1.82*s,0),Vector2(2.5*s,.68),Vector2(1.54*s,.68)],5.,5.2,R)
		_strang("torrahmen",_rechteck(1.54*s,2.5*s,.68,2.52),5.,5.2,G)
		_strang("torrahmen",[Vector2(1.54*s,2.52),Vector2(2.5*s,2.52),Vector2(1.82*s,3.2),Vector2(1.54*s,3.2)],5.,5.2,R)
		_b("rolltor",s*1.66,1.45,5.26,.19,2.78,.12,D)
		for j in 7:
			_b("warnung",s*1.66,.25+j*.38,5.343,.157,.18,.046,O)
		_b("ruecklicht",s*2.04,1.48,5.283,.38,1.62,.166,M)
		for j in 3:
			_b("bremslicht",s*2.04,1.04+.44*j,5.405,.28,.31,.078,R,lampe if j==2 else null)
	_b("sturz",0,2.975,5.10,3.08,.45,.20,G)
	_b("licht",0,2.97,5.223,2.19,.109,.046,H,lampe)
	for i in 12:
		var z:=5.20+i*.30
		var y:=-.10*i
		_rampenfeld(-1.54,1.54,z,y,.30,.17,M if i%2 else G)
		for x: float in [-1.40,1.40]:
			_rampenfeld(x-.085,x+.085,z,y+.085,.30,.085,O if i%2 else D)
		_rampenfeld(-1.17,1.17,z+.105,y-.035+.025,.081,.025,D)

func _rampenfeld(x0: float,x1: float,z: float,y: float,len_: float,h: float,col: Color) -> void:
	var a:=PackedVector3Array()
	var b:=PackedVector3Array()
	for q: Vector2 in _rechteck(x0,x1,y-h,y):
		a.append(_ort(q.x,q.y,z))
		b.append(_ort(q.x,q.y-len_/3,z+len_))
	w.ringplatte(_id("rampe"),a,b,col)

func _kanzel() -> void:
	for s: float in [-1,1]:
		var x:=s*.89
		_b("sockel",x,.24,-3.39,.55,.48,.56,G)
		_b("sitz",x,.59,-3.39,.78,.22,.74,D)
		_b("polster",x,.74,-3.45,.65,.08,.58,B)
		_b("lehne",x,1.14,-3.09,.78,.88,.14,G)
		_b("kopf",x,1.72,-3.09,.55,.28,.18,D)
		_b("leder",x,1.18,-3.215,.63,.74,.11,B)
		_b("marke",x,1.28,-3.007,.52,.085,.026,O)
		for j: float in [-1,1]:
			_b("konsole",x+j*.424,.82,-3.385,.068,.40,.45,G)
			_b("hebel",x+j*.424,1.07,-3.51,.069,.10,.118,O)
		# Auskragende Pulte auf zwei Stielen mit versenkten Anzeigen und Tastern
		for j: float in [-1,1]:
			_b("stiel",x+j*.39,.39,-4.55,.14,.78,.4,G)
		_b("pult",x,.92,-4.52,1.56,.28,.67,M)
		_b("panel",x,1.244,-4.67,1.48,.368,.24,D)
		for j: float in [-1,1]:
			var u:=x+.363*j
			_b("monitor",u,1.247,-4.532,.647,.287,.036,G,metall)
			for i in 4:
				var breite:=.086+.046*((i+int(j)+3)%4)
				_b("telemetrie",u-.24+breite*.5,1.16+i*.056,-4.504,breite,.027,.02,A,diode if i!=1 else lampe)
				_b("skala",u+.065+.051*i,1.21,-4.504,.031,.062+i*.036,.02,A,diode)
		for i in 11:
			_b("schalter",x-.63+.126*i,1.093,-4.342,.078,.066,.136,O if i%4==0 else D)
		_b("tritt",x,.06,-4.01,.57,.12,.26,G)
		_b("dachkonsole",x,3.04,-3.16,1.16,.32,1.21,D)
		for i in 5:
			_b("sicherung",x-.42+i*.21,2.822,-3.12,.14,.116,.61,M if i%2 else R)
			_b("kontrolllicht",x-.42+i*.21,2.743,-2.94,.086,.042,.093,A,diode)
	_b("mittelpult",0,.45,-3.37,.54,.90,1.12,G)
	_b("regler",0,.985,-3.49,.4,.17,.63,D)
	for i in 3:
		_b("schub",-.123+i*.123,1.145,-3.6,.068,.15,.22,O)
	# Druckschott mit abgeschrägtem Durchstieg
	for s: float in [-1,1]:
		_strang("schott",[Vector2(.74*s,0),Vector2(1.82*s,0),Vector2(2.5*s,.68),Vector2(.74*s,.68)],-2.13,-1.89,G)
		_strang("schott",_rechteck(.74*s,2.5*s,.68,2.52),-2.13,-1.89,L)
		_strang("schott",[Vector2(.74*s,2.52),Vector2(2.5*s,2.52),Vector2(1.82*s,3.2),Vector2(.74*s,3.2)],-2.13,-1.89,M)
		_b("dichtung",.815*s,1.3,-1.83,.15,2.60,.12,R)
		_b("notfach",1.58*s,1.52,-1.75,1.06,1.38,.28,G)
		for i in 3:
			_b("klappe",1.58*s,1.07+.45*i,-1.564,.94,.386,.092,M if i!=2 else R)
			_b("griff",1.58*s,1.09+.45*i,-1.48,.48,.068,.076,D)
	_b("schott",0,2.84,-2.01,1.48,.72,.24,G)
	_b("leitlicht",0,2.73,-1.854,1.23,.093,.072,H,lampe)

func _fracht() -> void:
	# Rollenbett, versetzte Verriegelungen und seitliche Ladungskassetten.
	for s: float in [-1,1]:
		_b("fuehrung",s*.872,.036,1.61,.156,.072,6.58,D)
		for j in 17:
			_b("rolle",s*.872,.103,-1.45+j*.38,.128,.062,.214,M,metall)
		for j in 4:
			var z: float=-1.24+j*1.63
			_b("bogen",s*2.412,1.6,z,.176,1.84,.186,G)
			_strang("bogen",[Vector2(2.5*s,.68),Vector2(2.324*s,.68),Vector2(1.644*s,0),Vector2(1.82*s,0)],z-.093,z+.093,G)
			_strang("bogen",[Vector2(2.5*s,2.52),Vector2(2.324*s,2.52),Vector2(1.644*s,3.2),Vector2(1.82*s,3.2)],z-.093,z+.093,G)
			_b("lasche",s*2.28,1.6,z,.088,.48,.165,O)
			_b("zurrpunkt",s*1.39,.058,z,.28,.116,.26,O)
			_b("verschluss",s*1.39,.135,z,.183,.038,.115,D)
			var m:=z+(.685 if j==3 else .79)
			_b("nische",s*2.463,1.58,m,.074,1.59,1.12,D)
			for i in 4:
				_b("register",s*2.38,1.86+i*.151,m,.092,.084,1.15,M)
			_b("spind",s*2.31,1.23,m,.232,.83,1.12,L if j%2==0 else R)
			_b("klinke",s*2.164,1.25,m,.06,.12,.60,D)
			if (s<0 and j<3) or (s>0 and j==2):
				_b("palette",s*1.405,.094,m,.79,.188,1.11,G)
				_b("fracht",s*1.405,.651,m,.71,.926,1.022,B if j==1 else M)
				_b("kistendeckel",s*1.405,1.18,m,.79,.132,1.10,L)
				for k: float in [-1,1]:
					_b("gurt",s*1.021,.651,m+k*.33,.058,.926,.106,O)
					_b("gurt",s*1.55,1.273,m+k*.33,1.01,.054,.106,O)
				_b("schild",s*1.031,.72,m,.038,.232,.38,H)
		_b("laufkatze",s*1.22,3.10,1.51,.26,.20,6.60,G)
		for j in 7:
			_b("kranschloss",s*1.22,2.94,-1.38+.96*j,.33,.12,.42,O)
		_b("decke",s*.72,3.14,1.55,.32,.12,6.52,M)
		for j in 4:
			_b("streifen",s*.72,3.0,-.96+1.62*j,.187,.16,1.26,H,lampe)
	for j in 10:
		_b("bodenrost",0,.018,-1.46+.646*j,1.39,.036,.604,G if j%2 else M)
		for s: float in [-1,1]:
			_b("markierung",s*.61,.048,-1.46+.646*j,.078,.024,.51,O)

func _licht(p: Vector3,col: Color,e: float,weite: float) -> void:
	var o:=OmniLight3D.new()
	o.position=p*U
	o.light_color=col
	o.light_energy=e
	o.light_specular=.32
	o.omni_range=weite
	o.omni_attenuation=1.38
	o.set_meta("raum","#haut")
	w.add_child(o)

func bauen(werft: Neubau) -> void:
	w=werft
	w.echte_leitungen()
	w.plan.d.titel="Basalt 07 · Marszubringer"
	w.start=_ort(0,1.64,.66)
	w.stil.wear=.87
	w.stil.grime=.57
	w.stil.tex_scale=.81
	metall=w.glattmaterial(.9,.19,.27)
	glas=w.glasmaterial()
	glas.albedo_color=Color(.075,.235,.284,.43)
	glas.metallic=.35
	glas.roughness=.14
	lampe=Look.glow(Color("ffb454"),1.7)
	diode=Look.glow(A,1.85)
	# Nur Sichtzellen, die Kollision kommt ausschließlich aus den einzelnen Blechen.
	w._cell("kanzel",_ort(-2.5,0,-6.32),_ort(2.5,3.2,-2.01),"kabine",Vector3.FORWARD)
	w._cell("fracht",_ort(-2.5,0,-2.01),_ort(2.5,3.2,5.2),"lager",Vector3.BACK)
	w.plan.d.raeume=[["kanzel","Fahrerstand",-2.5,0,2.01,2.5,3.2,6.32,"kabine"],["fracht","Umschlagdeck",-2.5,0,-5.2,2.5,3.2,2.01,"lager"]]
	for raum: Array in w.plan.d.raeume:
		for i in range(2,8):
			raum[i]=_mass(raum[i])
	_rumpf()
	_rampe()
	for s: float in [-1,1]:
		_gondel(s)
		_landung(s)
	_kanzel()
	_fracht()
	_licht(Vector3(0,2.46,-3.52),Color("ffdcad"),1.95,5.1)
	_licht(Vector3(0,2.39,-.61),Color("ffcb8b"),2.1,4.7)
	_licht(Vector3(0,2.48,2.76),Color("cbe4f3"),2.3,5.)
	w.freiraum("Ladeweg",AABB(_ort(-.69,.2,-2.64),_ort(1.38,2.22,7.92)))
