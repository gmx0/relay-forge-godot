extends SceneTree
var scene
var failures := 0
func _initialize():
	call_deferred("run")
func check(ok:bool,msg:String):
	if not ok:
		failures+=1
		push_error(msg)
func click(x:float,y:float):
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=Vector2(x,y)
		e.global_position=e.position
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		root.push_input(e,true)
func part(i:int):
	click(151+262*i,510)
func launch():
	click(750,649)
	for i in range(7): scene._process(0.65)
func restart():
	click(980,649)
func run():
	root.size=Vector2i(1100,720)
	scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	await process_frame
	for i in [0,1,2,3]: part(i)
	check(scene.cost()==7 and scene.parts.size()==4,"Assembly and budget")
	part(3)
	check(scene.parts.size()==4 and scene.cost()==7,"Reject over-budget part")
	launch()
	check(scene.cargo==[0,2,2] and scene.used==1,"Route boost fork extract")
	launch()
	check(scene.cargo==[0,3,3],"Repeat starts reset at A")
	click(980,421)
	for i in [1,3,3]: part(i)
	launch()
	check(scene.won and scene.ended and scene.used==3 and scene.cargo==[3,3,3],"Complete objective")
	restart()
	check(scene.cargo==[0,0,0] and scene.parts.is_empty() and scene.used==0 and not scene.ended,"Restart")
	for i in [3,0,1,2]: part(i)
	launch()
	check(scene.cost()==7 and scene.cargo==[1,0,0],"Same parts reversed behavior")
	for i in range(3): launch()
	check(scene.ended and not scene.won and scene.used==4,"Missed contract")
	restart()
	check(not scene.ended and scene.used==0,"Restart after loss")
	launch()
	check(scene.used==0 and not scene.running,"Reject empty launch")
	part(0); part(3)
	launch()
	check(scene.cargo==[0,0,0],"Hard channel rejects low strength")
	restart()
	part(1);part(0);part(3)
	click(100,420)
	check(scene.parts==["ROUTE","EXTRACT"],"Slot remove/left shift")
	if failures==0: print("RELAY FORGE VIEWPORT TEST PASSED")
	quit(1 if failures else 0)
