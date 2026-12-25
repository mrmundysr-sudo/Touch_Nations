extends SceneTree
const C=preload("res://scripts/ui/circuit.gd")
var u
var n=0
var fails=0
func _initialize():call_deferred("run")
func ck(b:bool,t:String):
	n+=1
	if not b:fails+=1;print("FAIL ",t)
func frame():
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
func grab(name:String):
	await frame()
	root.get_texture().get_image().save_png("res://docs/screenshots/route-"+name+("-wide" if root.size.x>1400 else "")+".png")
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u);await process_frame
	u.settings.sound=false;u.settings.motion=false;u.settings.speed=1;u.settings.intro=true
	u.g.start([{"name":"United States","ai":0,"color":0},{"name":"Canada","ai":2,"color":1},{"name":"Japan","ai":2,"color":2},{"name":"Brazil","ai":2,"color":3}],0,2764)
	var h=0
	for i in range(4):
		if u.g.p(i).ai==0:h=i
	u.g.s.turn=h;u.g.start_turn();u.g.p(h).pos=34
	u.g.p((h+1)%4).pos=17;u.g.p((h+2)%4).pos=9;u.g.p((h+3)%4).pos=27
	u.g.s.assets[1]={"owner":h,"paid":[80,80,80],"freeze":0}
	u.g.s.assets[7]={"owner":(h+1)%4,"paid":[100],"freeze":0}
	u.g.s.assets[25]={"owner":(h+2)%4,"paid":[160,160],"freeze":0}
	u.go("game");u.paused=true;await frame()
	var c=u.circuit
	ck(c.route_paths.size()==36,"every station has a directed connecting path")
	var endpoints=true
	for j in range(36):
		var path=c.route_paths[j]
		if not c.route_point(path,0).is_equal_approx(c.points[j]) or not c.route_point(path,1).is_equal_approx(c.points[(j+1)%36]):endpoints=false
	ck(endpoints,"all edges connect exact neighboring station centers")
	ck(c.route_paths[35].size()==4 and c.route_paths[35][1].x<c.route_paths[17][1].x,"separate assembly return and middle turn")
	ck(c.route_paths[8].size()==4 and c.route_paths[26].size()==4,"right-side bends")
	ck(c.route_point(c.route_paths[35],.5).x==c.route_paths[35][1].x,"pawn follows west return")
	ck(c.current_station==34 and c.destination_station==-1 and c.moving_seat==h,"current country tile highlighted before roll")
	await grab("ready")
	# Real roll dispatcher and real time, not a hand-edited dice result.
	u.paused=false;u.commit(u.g.action("roll","Roll"),int(u.g.s.serial));await frame()
	var steps=int(u.g.s.dice[0])+int(u.g.s.dice[1])
	var destination=posmod(34+steps,36)
	ck(u.circuit.destination_station==-1,"rolling dice do not reveal destination early")
	await create_timer(.73).timeout;await frame()
	ck(u.circuit.destination_station==destination,"destination visible once dice settle")
	ck(u.circuit.highlighted_edges.size()==steps and u.circuit.highlighted_edges[0]==34 and 35 in u.circuit.highlighted_edges,"exact rolled connecting route including wrap")
	await grab("dice")
	await create_timer(.25).timeout
	await frame()
	ck(u.moving_visual() and u.circuit.destination_station==destination,"destination remains marked during movement")
	ck(u.circuit.moving_seat==h and u.g.p(h).pos==destination,"visual route uses moving country and committed endpoint")
	await grab("moving")
	await create_timer(1.2).timeout;await frame()
	ck(u.circuit.current_station==destination and u.circuit.destination_station==-1 and u.circuit.highlighted_edges.is_empty(),"arrival clears route and HERE moves to landing")
	await grab("landed")
	# Reverse movement uses reversed numbered edges without modifying the board rules.
	u.paused=true;u.g.p(h).pos=34
	u.move_animation={"seat":h,"from":1,"steps":-3,"start":Time.get_ticks_msec(),"duration":10000}
	u.rebuild();await frame();c=u.circuit
	ck(c.destination_station==34 and c.highlighted_edges==[0,35,34],"reverse movement shares and reverses exact physical path")
	await grab("reverse")
	# Reduced motion keeps the current highlight but does not animate old routes.
	u.settings.motion=true;u.rebuild();await frame()
	ck(u.circuit.current_station==34 and u.circuit.destination_station==-1,"reduced motion highlights actual current tile")
	print("ROUTE ",n," checks failures ",fails,"; roll ",steps," from 34 to ",destination)
	quit(1 if fails else 0)
