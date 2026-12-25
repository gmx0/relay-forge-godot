extends Node2D

const MODULES = ["ROUTE", "BOOST", "FORK", "EXTRACT"]
const COSTS = {"ROUTE": 1, "BOOST": 2, "FORK": 2, "EXTRACT": 2}
const DESC = ["Next channel", "+1 next pulse", "Next pulse x2 sites", "Harvest selected"]
const COLORS = [Color("#53bfc8"), Color("#e6b963"), Color("#b4a1e6")]
const INK = Color("#e4edf3")
const DIM = Color("#8da7ba")
const LINE = Color("#34516a")
const POWER = 7
const QUOTA = 3
const SORTIES = 4
var parts: Array[String] = []
var cargo: Array[int] = [0,0,0]
var used := 0
var running := false
var ended := false
var won := false
var timer := 0.0
var pc := 0
var route := 0
var power := 1
var fork := false
var log_line := "Fit modules in order. Each sortie begins at A with power 1."
var event_text := ""
var pulse_flash := 0.0
var pulse_targets: Array[int] = []
var font: Font

func _ready():
	font = ThemeDB.fallback_font
	queue_redraw()

func reset():
	parts.clear()
	cargo = [0,0,0]
	used = 0
	running = false
	ended = false
	won = false
	timer = 0.0
	pc = 0
	route = 0
	power = 1
	fork = false
	pulse_flash = 0
	pulse_targets.clear()
	log_line = "Fit modules in order. Each sortie begins at A with power 1."
	event_text = ""
	queue_redraw()

func cost() -> int:
	var n := 0
	for part in parts:
		n += int(COSTS[part])
	return n

func palette_rect(i:int) -> Rect2:
	return Rect2(26 + 262*i, 476, 250, 68)

func slot_rect(i:int) -> Rect2:
	return Rect2(26 + 174*i, 388, 162, 66)

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			reset()
			return
		if event.keycode == KEY_SPACE:
			launch()
			return
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			add_part(MODULES[event.keycode-KEY_1])
			return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var p: Vector2 = event.position
		if Rect2(877,614,197,70).has_point(p):
			reset()
			return
		if Rect2(643,614,222,70).has_point(p):
			launch()
			return
		if running or ended: return
		if Rect2(894,388,180,66).has_point(p):
			parts.clear()
			log_line = "Assembly cleared."
		for i in range(MODULES.size()):
			if palette_rect(i).has_point(p):
				add_part(MODULES[i])
		for i in range(parts.size()):
			if slot_rect(i).has_point(p):
				parts.remove_at(i)
				log_line = "Module removed; remaining modules shift left."
				break
		queue_redraw()

func add_part(part:String):
	if running or ended: return
	if cost()+int(COSTS[part])>POWER or parts.size()>=5:
		log_line = "No fit: 7 power and 5 slots per drone."
	else:
		parts.append(part)
		log_line = "Installed " + part + ". Click a fitted module to remove it."
	queue_redraw()

func launch():
	if running or ended: return
	if not parts.has("EXTRACT"):
		log_line = "Fit at least one EXTRACT module first."
		queue_redraw()
		return
	running = true
	used += 1
	timer = 0.0
	pc = 0
	route = 0
	power = 1
	fork = false
	event_text = "Launching through A..."
	log_line = "Running sortie %d / %d. Modules execute left to right." % [used,SORTIES]
	queue_redraw()

func harvest(channel:int, strength:int) -> String:
	var hardness := 2 if channel==1 else 1
	var name: String = ["A","B","C"][channel]
	if strength<hardness:
		return name+": blocked"
	var collected := mini(strength, QUOTA - cargo[channel])
	cargo[channel] += collected
	return name+": +"+str(collected)

func step_module():
	if pc >= parts.size():
		running = false
		won = cargo[0]>=QUOTA and cargo[1]>=QUOTA and cargo[2]>=QUOTA
		ended = won or used>=SORTIES
		if won:
			log_line = "CONTRACT COMPLETE — all three depots supplied."
		elif ended:
			log_line = "OUT OF SORTIES — quota missed. Restart to refine the forge."
		else:
			log_line = "Drone docked. Edit the build or repeat it."
		return
	var part := parts[pc]
	pc += 1
	match part:
		"ROUTE":
			route = (route+1)%3
			event_text = "Route → " + ["A","B","C"][route]
		"BOOST":
			power += 1
			event_text = "Next extract power " + str(power)
		"FORK":
			fork = true
			event_text = "Next extract also reaches next channel."
		"EXTRACT":
			pulse_targets = [route]
			event_text = harvest(route,power)
			if fork:
				pulse_targets.append((route+1)%3)
				event_text += " · " + harvest((route+1)%3,power)
			pulse_flash = 0.85
			power = 1
			fork = false

func _process(delta):
	if pulse_flash>0:
		pulse_flash=maxf(0,pulse_flash-delta)
		queue_redraw()
	if running:
		timer += delta
		if timer>=0.62:
			timer=0
			step_module()
		queue_redraw()

func txt(pos:Vector2,s:String,size:int=19,col:Color=INK):
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func panel(rect:Rect2,c:Color,border:Color=LINE):
	draw_rect(rect,c)
	draw_rect(rect,border,false,2.0)

func _draw():
	if font==null: return
	draw_rect(Rect2(0,0,1100,720),Color("#0b1727"))
	for x in range(10,1100,48):
		draw_line(Vector2(x,0),Vector2(x,720),Color("#102337"))
	for y in range(0,720,48):
		draw_line(Vector2(0,y),Vector2(1100,y),Color("#102337"))
	txt(Vector2(26,42),"RELAY FORGE",36)
	txt(Vector2(310,39),"// Salvage drone assembly",21,DIM)
	txt(Vector2(26,72),"Design a drone to collect 3 salvage from each channel in 4 sorties. B needs power 2.",21)
	txt(Vector2(840,39),"SORTIES  %d / %d" % [used,SORTIES],22,Color("#dcba74"))
	for i in range(3):
		var x := 26+350*i
		var re := Rect2(x,98,340,208)
		var c: Color = COLORS[i]
		panel(re,Color("#11273a"),c if running and route==i else LINE)
		var center := Vector2(x+170,161)
		draw_circle(center,44,Color("#172e40"))
		draw_arc(center,43,0,TAU,40,c,3.0,true)
		draw_rect(Rect2(center-Vector2(18,18),Vector2(36,36)),c,false,3)
		draw_line(center-Vector2(0,28),center+Vector2(0,28),c,2)
		draw_line(center-Vector2(28,0),center+Vector2(28,0),c,2)
		if pulse_flash>0 and pulse_targets.has(i):
			draw_circle(center,44+20*(1-pulse_flash),Color(c, pulse_flash*0.35))
		txt(Vector2(x+18,124),["A / LATTICE","B / SEALED","C / GLASS"][i],18,c)
		txt(Vector2(x+18,226),"Hardness %d" % (2 if i==1 else 1),18,DIM)
		for j in range(QUOTA):
			draw_rect(Rect2(x+18+100*j,240,91,35),c if cargo[i]>j else Color("#263d50"))
		txt(Vector2(x+18,297),"%d / %d recovered" % [cargo[i],QUOTA],18)
	var status := "DRONE DOCKED" if not running else "CHANNEL %s  ·  POWER %d%s" % [["A","B","C"][route],power,"  ·  FORK READY" if fork else ""]
	txt(Vector2(26,339),status,21,Color("#89d4b3"))
	txt(Vector2(560,339),event_text,20,DIM)
	txt(Vector2(26,376),"MODULE CHAIN  →  LEFT TO RIGHT",20,INK)
	txt(Vector2(744,376),"POWER %d / %d" % [cost(),POWER],20,Color("#e6b963"))
	for i in range(5):
		var re := slot_rect(i)
		var active := running and pc == i+1
		panel(re,Color("#284558") if active else Color("#162c40"),Color("#e6b963") if active else LINE)
		txt(re.position+Vector2(10,22),"%02d" % (i+1),16,DIM)
		txt(re.position+Vector2(10,50),parts[i] if i<parts.size() else "EMPTY",20,INK if i<parts.size() else DIM)
	panel(Rect2(894,388,180,66),Color("#1d3447"))
	txt(Vector2(918,430),"CLEAR",24)
	for i in range(4):
		var re := palette_rect(i)
		panel(re,Color("#1a3449"))
		txt(re.position+Vector2(12,26),"%d  %s  ·  %d" % [i+1,MODULES[i],COSTS[MODULES[i]]],20)
		txt(re.position+Vector2(12,51),DESC[i],17,DIM)
	txt(Vector2(26,574),log_line,21,Color("#90deb4") if won else (Color("#ed9490") if ended else INK))
	txt(Vector2(26,602),"Boost and Fork reset after Extract. Route persists only within the sortie.",18,DIM)
	panel(Rect2(643,614,222,70),Color("#264f51"),Color("#73cacc"))
	txt(Vector2(664,655),"LAUNCH [SPACE]",23)
	panel(Rect2(877,614,197,70),Color("#26374c"))
	txt(Vector2(901,655),"RESTART [R]",23)
	txt(Vector2(26,645),"Click parts to fit; click slots to remove.",20,DIM)
	txt(Vector2(26,675),"No combat. Every sortie costs one launch.",18,DIM)
