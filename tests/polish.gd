extends SceneTree
const G=preload("res://scripts/core/game.gd")
var u
var n=0
var fails=0
func _initialize():call_deferred("run")
func ck(b:bool,t:String):
	n+=1
	if not b:fails+=1;print("FAIL ",t)
func find(node,t):
	if node is Button and node.text==t and not node.disabled:return node
	for c in node.get_children():
		var b=find(c,t)
		if b!=null:return b
	return null
func hit(t):
	var b=find(u,t)
	if b==null:ck(false,"missing "+t);return
	b.pressed.emit()
	await process_frame
func texts(node):
	var a=[]
	if node is Label:a.append(node.text)
	for c in node.get_children():a.append_array(texts(c))
	return a
func grab(name):
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/screenshots/"+"plates-"+name+("-wide" if root.size.x>1400 else "")+".png")
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u);await process_frame
	u.settings.sound=false;u.settings.motion=false;u.settings.speed=1;u.settings.intro=true
	u.g.start([{"name":"United States","ai":0,"color":0},{"name":"Canada","ai":2,"color":1},{"name":"Japan","ai":2,"color":2},{"name":"Brazil","ai":2,"color":3}],0,1201)
	var human=0
	for i in range(4):
		if u.g.p(i).ai==0:human=i
	u.g.s.turn=human;u.g.start_turn();u.go("game");u.paused=true
	await grab("polish-board")
	ck(u.circuit.points.size()==36,"all station hit points")
	var diameter=u.circuit.tile_rects[8].end.x-u.circuit.tile_rects[0].position.x
	print("BOARD DIAMETER ",diameter)
	ck(diameter>420,"larger tabletop on 1280x720")
	ck(u.circuit.token_bounds.size()==4 and u.circuit.flag_cache.size()==4,"four flag pawns")
	ck(str(texts(u)).contains("YOU · United States"),"own resources visible")
	ck(find(u,"Buy 1 Energy · 50 Credits")==null,"market transactions hidden")
	await hit("Market");ck(find(u,"Buy 1 Energy · 50 Credits")!=null,"market panel opens")
	var c=u.g.p(human).cash;var r=u.g.p(human).r[0];await hit("Buy 1 Energy · 50 Credits")
	ck(u.g.p(human).cash==c-50 and u.g.p(human).r[0]==r+1,"market actual transaction")
	await grab("polish-market");await hit("Back to board")
	# Simulate a real station tap using the screen-space point calculated by its canvas.
	u.g.s.assets[7]={"owner":(human+1)%4,"paid":[100],"freeze":0};u.rebuild();await process_frame;await RenderingServer.frame_post_draw
	var e=InputEventMouseButton.new();e.pressed=true;e.button_index=MOUSE_BUTTON_LEFT;e.position=u.circuit.points[7];u.circuit._gui_input(e);await process_frame
	ck(u.inspecting and u.selected==7,"station tap opens inspector")
	var t=str(texts(u));ck(t.contains("Sunspire Solar Farm") and t.contains("Owner:") and t.contains("Landing fee: 52 Credits") and t.contains("Upgrade level 1"),"station name owner fee level")
	await grab("polish-station")
	await hit("Back to turn")
	# Mandatory landing stays intact while inspecting a different station.
	u.g.s.phase="buy";u.g.s.pending={"station":1};u.inspect_station(7);await process_frame
	ck(u.g.s.phase=="buy" and int(u.g.s.pending.station)==1,"inspection doesn't alter mandatory landing")
	await hit("Back to turn");ck(find(u,"Buy · 120 Credits")!=null,"mandatory action restored")
	u.g.start_turn();u.g.s.turn=(human+1)%4;u.g.start_turn();u.rebuild();await process_frame
	ck(str(texts(u)).contains("YOU · United States") and u.own_seat()==human,"own resources during AI")
	u.g.s.turn=human;u.g.start_turn();u.rebuild();await process_frame;u.paused=false
	var before=int(u.g.p(human).pos);await hit("ROLL DICE")
	ck(u.g.s.phase=="move" and int(u.g.p(human).pos)==before,"dice committed before position change")
	var dice=u.g.s.dice.duplicate();ck(find(u,"Move")==null,"no manual bypass of dice animation");u.commit(u.g.action("move","Move"),int(u.g.s.serial));ck(u.g.s.phase=="move","early move action blocked");await create_timer(.2).timeout;await grab("polish-dice")
	ck(u.g.s.dice==dice and int(u.g.p(human).pos)==before,"animation cannot reroll or move early")
	await create_timer(.80).timeout
	ck(u.g.p(human).pos==posmod(before+dice[0]+dice[1],36),"actual move after settled dice")
	await grab("polish-moving")
	ck(str(texts(u)).contains("YOU · United States"),"personal tray still visible during movement")
	ck(u.move_animation.steps==dice[0]+dice[1],"movement follows committed dice")
	await create_timer(1.1).timeout
	ck(not u.moving_visual(),"movement animation releases interaction")
	u.paused=true;u.settings.text=2;u.rebuild();await grab("polish-text130")
	print("POLISH ",n," checks failures ",fails)
	quit(1 if fails else 0)
