class_name Builder
extends RefCounted
## Raeume als Quader-Hohlraeume. Die Waende sind der Rand ihrer Vereinigung: Wo sich zwei Hohlraeume beruehren,
## entsteht von selbst eine Oeffnung. Jede Wand besteht aus einzelnen Platten (spaeter einzeln schneidbar).

class Cell:
	var name := ""
	var box := AABB()
	var style := ""
	var open_face := Vector3.ZERO  ## diese Seite bleibt offen (ins All)
	var frei := false              ## Zwischenraum: kein eigener Kasten, nur fuer die Sichtbarkeit
	var rumpf: Rumpf               ## Zwischenraum mit abgeschraegten Kanten
	func _init(n: String, a: Vector3, b: Vector3, s: String, o := Vector3.ZERO) -> void:
		name = n
		box = AABB(a, b - a)
		style = s
		open_face = o
	## Liegt der Punkt im Raum?
	func hat(p: Vector3) -> bool:
		return box.has_point(p) and (rumpf == null or rumpf.drin(p))

const STYLES := {
	"hangar": {"base": "7d8587", "alt": "6b7376", "accent": "d0632f", "panel": 1.75, "rough": 0.6, "rib": 0.0},
	"gang": {"base": "b9b9b0", "alt": "9da29f", "accent": "3f8fbf", "panel": 1.2, "rough": 0.5, "rib": 2.0},
	"crew": {"base": "b8aa90", "alt": "9c8f78", "accent": "b5652f", "panel": 1.4, "rough": 0.65, "rib": 0.0},
	"lager": {"base": "77806f", "alt": "666f60", "accent": "d9b44a", "panel": 1.4, "rough": 0.65, "rib": 0.0},
	"schacht": {"base": "565d62", "alt": "474d52", "accent": "d9b44a", "panel": 0.9, "rough": 0.5, "rib": 1.1},
	"reaktor": {"base": "4c5a60", "alt": "3e4a50", "accent": "7fd3d0", "panel": 1.7, "rough": 0.45, "rib": 0.0},
	"basis": {"base": "6f7d72", "alt": "566158", "accent": "d9b44a", "panel": 1.5, "rough": 0.75, "rib": 0.0},
	"stollen": {"base": "4e4a45", "alt": "3d3a37", "accent": "b5652f", "panel": 1.1, "rough": 0.85, "rib": 0.0},
	"tuer": {"base": "5a6064", "alt": "5a6064", "accent": "d9b44a", "panel": 3.0, "rough": 0.5, "rib": 0.0},
	"luxus": {"base": "f1f0ea", "alt": "e6e3d9", "accent": "c9a45a", "panel": 3.4, "rough": 0.3, "rib": 0.0, "glatt": true},
	"kabine": {"base": "b3ab95", "alt": "989179", "accent": "7a3b34", "panel": 1.3, "rough": 0.62, "rib": 0.0},
	"trakt": {"base": "7d8772", "alt": "687260", "accent": "d9b44a", "panel": 1.4, "rough": 0.62, "rib": 0.0},
	"schiff": {"base": "b0a88f", "alt": "7f8a76", "accent": "c8743a", "panel": 1.1, "rough": 0.62, "rib": 0.0},
	"laderaum": {"base": "6c7566", "alt": "57604f", "accent": "d9a03a", "panel": 1.35, "rough": 0.7, "rib": 0.0},
	"kasten": {"base": "8f9b9d", "alt": "7a878b", "accent": "c8743a", "panel": 1.9, "rough": 0.6, "rib": 0.0},
	"huelle": {"base": "a3a39a", "alt": "8d8f89", "accent": "c8743a", "panel": 3.2, "rough": 0.6, "rib": 0.0},
	# Crewcontainer: Wellblech im Rahmen
	"c_gruen": {"base": "5f6b52", "alt": "4c5743", "blech": true},
	"c_creme": {"base": "bdb196", "alt": "a3967b", "blech": true},
	"c_rot": {"base": "74352f", "alt": "5e2b28", "blech": true},
	"c_grau": {"base": "888b86", "alt": "72766f", "blech": true},
	"c_rost": {"base": "7a5038", "alt": "614132", "blech": true},
}


## Offene Paneele mit erfundenen Leitungen und Zierstreifen. Schiffe nach KONZEPT_MODULE.md schalten beides ab.
static var attrappen := true


## Alle Randflaechen einer Menge von Quadern. out = -1: Waende zeigen nach innen (Raeume), +1: nach aussen (Huelle)
static func faces(cells: Array[Cell], me: Cell, holes: Array[Cell]) -> Array:
	var out := []
	for a in 3:
		var u := (a + 1) % 3
		var v := (a + 2) % 3
		for s: float in [-1.0, 1.0]:
			var axis := Vector3.ZERO
			axis[a] = s
			if me.open_face == axis:
				continue
			var plane := me.box.position[a] if s < 0.0 else me.box.end[a]
			var rects: Array[Rect2] = [Rect2(me.box.position[u], me.box.position[v], me.box.size[u], me.box.size[v])]
			var gaps := []
			var others: Array[Cell] = []
			others.append_array(cells)
			others.append_array(holes)
			for o in others:
				if o == me:
					continue
				var p := plane + s * 0.01
				if p <= o.box.position[a] or p >= o.box.end[a]:
					continue
				var gap := Rect2(o.box.position[u], o.box.position[v], o.box.size[u], o.box.size[v])
				rects = _cut(rects, gap)
				gaps.push_back(gap)
			for r in rects:
				if r.size.x > 0.02 and r.size.y > 0.02:
					out.push_back({"a": a, "s": s, "plane": plane, "rect": r, "gaps": gaps})
	return out


static func _cut(rects: Array[Rect2], c: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r in rects:
		var i := r.intersection(c)
		if i.size.x <= 0.001 or i.size.y <= 0.001:
			out.push_back(r)
			continue
		if i.position.x > r.position.x + 0.001:
			out.push_back(Rect2(r.position.x, r.position.y, i.position.x - r.position.x, r.size.y))
		if i.end.x < r.end.x - 0.001:
			out.push_back(Rect2(i.end.x, r.position.y, r.end.x - i.end.x, r.size.y))
		if i.position.y > r.position.y + 0.001:
			out.push_back(Rect2(i.position.x, r.position.y, i.size.x, i.position.y - r.position.y))
		if i.end.y < r.end.y - 0.001:
			out.push_back(Rect2(i.position.x, i.end.y, i.size.x, r.end.y - i.end.y))
	return out


## Baut Netz und Kollision fuer eine Zelle. facing: -1 nach innen, +1 nach aussen.
## Jede Wand (alle Rechtecke einer Ebene) bekommt ein eigenes Netz und wird in walls als schneidbar eingetragen.
static func build(cell: Cell, fs: Array, facing: float, rng: RandomNumberGenerator, walls: Array[Wall], ribs: Array = []) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = cell.name
	body.collision_layer = Player.LAYER_WORLD
	body.collision_mask = 0
	var st: Dictionary = STYLES[cell.style]
	var by_side := {}
	for f: Dictionary in fs:
		var key := [f.a, f.s]
		if not by_side.has(key):
			by_side[key] = []
		by_side[key].push_back(f)
	for key: Array in by_side:
		var a: int = key[0]
		var u := (a + 1) % 3
		var v := (a + 2) % 3
		var n := Vector3.ZERO          # zeigt in den begehbaren Raum
		n[a] = key[1] * facing
		var up := Vector3.BACK if a == 1 else Vector3.UP
		var right := up.cross(n)
		var k := MeshKit.new()
		var o := cell.box.get_center()
		o[a] = by_side[key][0].plane
		var wall := Wall.new()
		wall.cell = cell.name
		wall.hull = facing > 0.0
		wall.frame = Transform3D(Basis(right, up, n), o)
		wall.body = body
		var inv := wall.frame.affine_inverse()
		for f: Dictionary in by_side[key]:
			var r: Rect2 = f.rect
			var c := Vector3.ZERO
			c[a] = f.plane
			c[u] = r.get_center().x
			c[v] = r.get_center().y
			var sz := Vector3.ZERO
			sz[a] = 0.2
			sz[u] = r.size.x
			sz[v] = r.size.y
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = sz
			cs.shape = bs
			cs.position = c - n * 0.1
			body.add_child(cs)
			wall.shapes.push_back(cs)
			var w := absf(sz.dot(right.abs()))
			var h := absf(sz.dot(up))
			var lc := inv * c
			wall.rects.push_back(Rect2(lc.x - w * 0.5, lc.y - h * 0.5, w, h))
			k.push_x(Transform3D(Basis(right, up, n), c))
			_wall(k, w, h, st, cell.style, a, rng, wall, Vector2(lc.x, lc.y))
			k.pop()
		for g: Rect2 in by_side[key][0].gaps:
			var p := Vector3.ZERO
			p[a] = o[a]
			p[u] = g.position.x
			p[v] = g.position.y
			var q := p
			q[u] = g.end.x
			q[v] = g.end.y
			var gr := Rect2((inv * p).x, (inv * p).y, 0, 0).expand(Vector2((inv * q).x, (inv * q).y))
			wall.blobs.push_back(PackedVector2Array([gr.position, Vector2(gr.end.x, gr.position.y), gr.end, Vector2(gr.position.x, gr.end.y)]))
		for rb: Dictionary in ribs:
			if rb.axis == a and rb.s == key[1]:
				k.mat(rb.col, 0.55, 0.45).box(rb.size, 0.012, rb.at)
		var mi := MeshInstance3D.new()
		mi.mesh = k.commit()
		mi.material_override = Look.variant(0.32 if not wall.hull else 0.12, 0.6, 0.7) if not bool(st.get("glatt", false)) else Look.variant(0.5, 0.06, 0.04)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
		wall.mi = mi
		wall.place()
		walls.push_back(wall)
	return body


static func _wall(k: MeshKit, w: float, h: float, st: Dictionary, style: String, axis: int, rng: RandomNumberGenerator, wall: Wall, mid: Vector2) -> void:
	if st.has("blech"):
		_sheet(k, w, h, st, rng, wall, mid)
		return
	var hull := style == "huelle"
	var deep := 0.17 if not hull else 0.12
	# dunkler Grund hinter den Platten
	k.mat(Color("1b1f22"), 0.2, 0.8)
	k.box(Vector3(w, h, 0.02), 0.0, Vector3(0, 0, -deep - 0.01))
	var ps: float = st.panel
	var nx := maxi(1, roundi(w / ps))
	var ny := maxi(1, roundi(h / (ps * 0.9)))
	var pw := w / nx
	var ph := h / ny
	var base := Color(st.base as String)
	var alt := Color(st.alt as String)
	var acc := Color(st.accent as String)
	var offen := {}
	for ix in nx:
		for iy in ny:
			var c := Vector3((ix + 0.5) * pw - w * 0.5, (iy + 0.5) * ph - h * 0.5, 0)
			var q := rng.randf()
			var col := base.lerp(alt, rng.randf()).darkened(rng.randf() * 0.12)
			var small := pw < 0.45 or ph < 0.45
			if q < 0.07 and attrappen and not small and not hull:
				_open_panel(k, c, pw, ph, rng)
				offen[Vector2i(ix, iy)] = true
				continue
			k.mat(col, 0.25, st.rough)
			k.push(c + Vector3(0, 0, -0.03), Vector3(0, 0, 0))
			k.box(Vector3(pw - 0.016, ph - 0.016, 0.06), 0.012)
			if not small and not bool(st.get("glatt", false)):
				if q < 0.26:      # aufgesetztes Feld
					k.mat(alt.darkened(0.12), 0.35, 0.5).box(Vector3(pw * 0.72, ph * 0.66, 0.02), 0.008, Vector3(0, 0, 0.036))
					wall.relief.push_back([_area(mid + Vector2(c.x, c.y), pw * 0.72, ph * 0.66), 0.016])
				elif q < 0.34:    # Lueftungsschlitze
					k.mat(Color("23282c"), 0.3, 0.6)
					for s in 5:
						k.box(Vector3(pw * 0.55, 0.022, 0.014), 0.004, Vector3(0, (s - 2) * minf(0.07, ph * 0.12), 0.033))
						wall.relief.push_back([_area(mid + Vector2(c.x, c.y + (s - 2) * minf(0.07, ph * 0.12)), pw * 0.55, 0.022), 0.01])
				elif q < 0.42 and attrappen:    # Farbstreifen
					k.mat(acc, 0.05, 0.6).box(Vector3(pw - 0.05, 0.09 if not hull else 0.3, 0.008), 0.002, Vector3(0, ph * 0.22, 0.032))
					wall.relief.push_back([_area(mid + Vector2(c.x, c.y + ph * 0.22), pw - 0.05, 0.09 if not hull else 0.3), 0.006])
				elif q < 0.47 and axis != 1:
					k.mat(acc.darkened(0.1), 0.0, 0.7).push(Vector3(-pw * 0.18, -ph * 0.26, 0.0306))
					k.label(["AF-%d" % rng.randi_range(10, 99), "DECK %d" % rng.randi_range(1, 4), "HBS", "O2", "LOX"][rng.randi() % 5], 0.075 if not hull else 0.5)
					k.pop()
				if q > 0.55:
					k.mat(Color("7b7f80"), 0.75, 0.4)
					for sx: float in [-1.0, 1.0]:
						for sy: float in [-1.0, 1.0]:
							k.push(Vector3(sx * (pw * 0.5 - 0.055), sy * (ph * 0.5 - 0.055), 0.034), Vector3(90, 0, 0)).cyl(0.016 if not hull else 0.04, 0.01, 6, 0.0).pop()
			k.pop()
	# Daemmkern: verbindet die Platten mit dem Blech dahinter. Ohne ihn waeren es zwei Waende mit Luft dazwischen, und ein
	# ausgeschnittenes Stueck bestuende aus zwei Teilen, die nichts zusammenhaelt. Je Feld ohne offene Stelle ein Koerper,
	# denn jedes Dreieck der Wand kostet beim Schneiden Zeit
	k.mat(Color("2b2722"), 0.0, 0.95)
	for iy in ny:
		for ix in nx:
			if offen.has(Vector2i(ix, iy)):
				continue
			var bx := ix
			while bx + 1 < nx and not offen.has(Vector2i(bx + 1, iy)):
				bx += 1
			var by := iy
			while by + 1 < ny and range(ix, bx + 1).all(func(x: int) -> bool: return not offen.has(Vector2i(x, by + 1))):
				by += 1
			for x in range(ix, bx + 1):
				for y in range(iy, by + 1):
					offen[Vector2i(x, y)] = true
			k.box(Vector3((bx - ix + 1) * pw - 0.02, (by - iy + 1) * ph - 0.02, deep - 0.05), 0.0, Vector3((ix + bx + 1) * 0.5 * pw - w * 0.5, (iy + by + 1) * 0.5 * ph - h * 0.5, -(deep + 0.06) * 0.5))


static func _area(c: Vector2, w: float, h: float) -> Rect2:
	return Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)


## Containerwand: Rahmen aus Traegern, dazwischen Wellblech mit Beulen und Flicken.
static func _sheet(k: MeshKit, w: float, h: float, st: Dictionary, rng: RandomNumberGenerator, wall: Wall, mid: Vector2) -> void:
	var base := Color(st.base as String)
	var alt := Color(st.alt as String)
	k.mat(alt.darkened(0.25), 0.35, 0.7)
	k.box(Vector3(w, h, 0.02), 0.0, Vector3(0, 0, -0.13))
	var rim := minf(0.13, minf(w, h) * 0.3)
	k.mat(alt, 0.45, 0.55)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(rim, h - 0.004, 0.14), 0.014, Vector3(s * (w - rim) * 0.5, 0, -0.07))
		if w > rim * 2.5:
			k.box(Vector3(w - rim * 2.0, rim, 0.12), 0.012, Vector3(0, s * (h - rim) * 0.5, -0.07))
	var iw := w - rim * 2.0
	var ih := h - rim * 2.0
	if iw < 0.12 or ih < 0.12:
		return
	wall.relief.push_back([_area(mid, iw, ih), -0.12])
	var n := maxi(1, roundi(iw / 0.27))
	for i in n:
		var c := base.lerp(alt, rng.randf() * 0.5).darkened(rng.randf() * 0.1)
		var x := (i + 0.5) * iw / n - iw * 0.5
		k.mat(c, 0.35, 0.6)
		k.push(Vector3(x, 0, -0.085), Vector3(0, rng.randf_range(-3.0, 3.0) if rng.randf() < 0.2 else 0.0, 0))
		k.box(Vector3(iw / n * 0.62, ih, 0.07), 0.022)
		wall.relief.push_back([_area(mid + Vector2(x, 0), iw / n * 0.62, ih), -0.05])
		k.pop()
	if iw > 1.2 and ih > 1.2 and rng.randf() < 0.5: # aufgeschweisster Flicken
		k.mat(Color("7a5038"), 0.6, 0.7)
		k.push(Vector3(rng.randf_range(-0.3, 0.3) * iw, rng.randf_range(-0.3, 0.3) * ih, -0.041), Vector3(0, 0, rng.randf_range(-9, 9)))
		k.box(Vector3(0.5, 0.38, 0.022), 0.006)
		k.pop()


## Fehlende Platte: Rahmen, dahinter Rohre und Kabel
static func _open_panel(k: MeshKit, c: Vector3, pw: float, ph: float, rng: RandomNumberGenerator) -> void:
	k.push(c)
	k.mat(Color("4a5054"), 0.5, 0.5)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.05, ph - 0.02, 0.15), 0.006, Vector3(s * (pw * 0.5 - 0.035), 0, -0.085))
		k.box(Vector3(pw - 0.12, 0.05, 0.15), 0.006, Vector3(0, s * (ph * 0.5 - 0.035), -0.085))
	var y := -ph * 0.5 + 0.12
	while y < ph * 0.5 - 0.1:
		var r := rng.randf_range(0.012, 0.045)
		var cc := Color(["7e8487", "b07a52", "c8443a", "3f8fbf", "d9b44a", "2f3235"][rng.randi() % 6] as String)
		k.mat(cc, 0.6 if r > 0.03 else 0.0, 0.45)
		var b := rng.randf_range(-0.04, 0.04) * float(r < 0.025)
		k.tube(MeshKit.smooth_points(PackedVector3Array([Vector3(-pw * 0.5 + 0.03, y, -0.11), Vector3(-pw * 0.15, y + b, -0.1 + absf(b)), Vector3(pw * 0.2, y - b, -0.11), Vector3(pw * 0.5 - 0.03, y, -0.11)]), 3), r, 8, false)
		y += r * 2.0 + rng.randf_range(0.02, 0.07)
	k.pop()
