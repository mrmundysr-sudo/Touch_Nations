extends SceneTree
const G=preload("res://scripts/core/game.gd")
const Store=preload("res://scripts/core/store.gd")
var u
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(v:bool,t:String):
	n+=1
	if not v:fail+=1;print("FAIL ",t)
func find(node,t:String):
	if node is Button and node.text==t and not node.disabled:return node
	for child in node.get_children():
		var b=find(child,t)
		if b!=null:return b
	return null
func frame():
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
func hit(t:String):
	var b=find(u,t)
	if b==null:ck(false,"button "+t);return
	b.pressed.emit();await frame()
	if u.handoff:
		var ready=find(u,"Ready")
		if ready!=null:ready.pressed.emit()
		await frame()
func badge(j:int,i:int)->bool:
	var c=u.circuit
	if not c.owner_badges.has(j):return false
	var b=c.owner_badges[j]
	return b.owner==i and b.country==u.g.p(i).name and b.texture==c.flag_cache[str(b.country)] and b.texture!=null and b.rect.size.x>=15
func grab(name:String):
	await frame()
	root.get_texture().get_image().save_png("res://docs/screenshots/owner-"+name+("-wide" if root.size.x>1400 else "")+".png")
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u);await frame()
	u.settings.sound=false;u.settings.motion=true;u.settings.intro=true
	u.g.start([{"name":"United States","ai":0,"color":0},{"name":"Canada","ai":0,"color":1},{"name":"Japan","ai":0,"color":2},{"name":"Brazil","ai":0,"color":3}],0,2764)
	var us=0
	for i in range(4):
		if u.g.p(i).name=="United States":us=i
	var start=posmod(us-1,4)
	u.g.s.turn=start;u.g.start_turn();u.g.s.goals=[]
	u.g.p(start).pos=1;u.g.landing(0)
	u.go("game");u.paused=true;await frame()
	ck(not u.circuit.owner_badges.has(1) and u.g.s.assets[1].owner==-1,"unowned project has no flag")
	await hit("Auction instead")
	ck(u.g.s.phase=="auction" and u.g.actor()==us,"real USA auction opportunity")
	var balance=int(u.g.p(us).cash)
	await hit("Bid 20 Credits")
	ck(u.g.s.pending.leader==us and u.g.s.assets[1].owner==-1 and not u.circuit.owner_badges.has(1),"standing bid does not confer ownership")
	for i in range(3):await hit("PASS AUCTION")
	ck(u.g.s.phase=="manage" and u.g.s.assets[1].owner==us and u.g.p(us).cash==balance-20,"USA wins after others pass and pays exact winning bid")
	ck(badge(1,us),"USA flag permanently rendered on winning project")
	# Move every pawn away: the ownership flag must remain even on an empty tile.
	for i in range(4):u.g.p(i).pos=10+i
	u.rebuild();await frame()
	ck(badge(1,us) and u.circuit.token_bounds.all(func(t):return t.station!=1),"deed flag survives pawn departure")
	await grab("auction-win")
	u.save()
	var restored=G.new()
	ck(Store.load_into(restored) and restored.s.assets[1].owner==us,"award saved and reloaded")
	u.g=restored;u.rebuild();await frame()
	ck(badge(1,us),"same flag rendered after reload")
	# Direct acquisition and ownership transfer use the same display, not a bid-only marker.
	var other=(us+1)%4
	u.g.s.turn=other;u.g.start_turn();u.g.p(other).pos=6;u.g.landing(0);u.rebuild();await frame()
	await hit("Buy · %d Credits"%u.g.board[6].price)
	ck(badge(6,other),"gateway purchase receives buyer flag")
	u.g.s.turn=us;u.g.management()
	ck(u.g.dispatch({"t":"offer","to":other,"give":u.g.pack(0,[0,0,0],[1]),"take":u.g.pack(10)}),"legal transfer offer")
	ck(u.g.dispatch(u.g.legal().filter(func(a):return a.t=="accept")[0]),"legal transfer accepted")
	u.rebuild();await frame()
	ck(badge(1,other) and not badge(1,us),"transferred tile uses new owner, not former flag")
	# Show every participating flag, upgrade level and a frozen deed in one shot.
	for i in range(4):
		var j=[3,7,13,19][i]
		u.g.s.assets[j]={"owner":i,"paid":[80,80,80],"freeze":0}
		u.g.p(i).pos=24
	u.g.s.assets[25]={"owner":us,"paid":[],"freeze":110}
	u.g.s.turn=us;u.g.start_turn();u.rebuild();await frame()
	var good=true
	for j in [1,3,6,7,13,19,25]:
		if not badge(j,int(u.g.s.assets[j].owner)):good=false
	ck(good,"all project and gateway flags reflect actual owners including frozen property")
	var separated=true
	for j in u.circuit.owner_badges:
		var b=u.circuit.owner_badges[j]
		if b.rect.position.y< u.circuit.tile_rects[j].position.y+24 and (b.rect.position.x<b.number_right or b.rect.end.x>b.pip_left):separated=false
	ck(separated,"flag header does not overlap station number or upgrade pips")
	await grab("all-countries")
	u.settings.text=2;u.rebuild();await frame()
	ck(badge(25,us) and badge(1,other),"130 percent text retains ownership flags")
	await grab("text130")
	print("OWNERSHIP ",n," checks failures ",fail)
	quit(1 if fail else 0)
