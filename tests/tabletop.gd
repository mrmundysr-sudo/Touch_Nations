extends SceneTree
const G=preload("res://scripts/core/game.gd")
const C=preload("res://scripts/ui/circuit.gd")
var u
var n=0
var fails=0
func _initialize():call_deferred("run")
func ck(b:bool,t:String):
	n+=1
	if not b:fails+=1;print("FAIL ",t)
func texts(node):
	var a=[]
	if node is Label:a.append(node.text)
	for c in node.get_children():a.append_array(texts(c))
	return a
func find(node,t,disabled=true):
	if node is Button and node.text==t and (disabled or not node.disabled):return node
	for c in node.get_children():
		var b=find(c,t,disabled)
		if b!=null:return b
	return null
func grab(name):
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/screenshots/"+"plates-"+name+("-wide" if root.size.x>1400 else "")+".png")
func tap_station(j,edge:float):
	var c=u.circuit
	var e=InputEventMouseButton.new();e.pressed=true;e.button_index=MOUSE_BUTTON_LEFT
	e.position=c.tile_rects[j].get_center()+Vector2(edge,0)
	c._gui_input(e)
	await process_frame;await RenderingServer.frame_post_draw
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u);await process_frame
	u.settings.sound=false;u.settings.motion=true;u.settings.speed=1;u.settings.intro=true
	u.g.start([{"name":"United States","ai":0,"color":0},{"name":"Canada","ai":2,"color":1},{"name":"Japan","ai":2,"color":2},{"name":"Brazil","ai":2,"color":3}],0,2764)
	var human=0
	for i in range(4):
		if u.g.p(i).ai==0:human=i
	u.g.s.turn=human;u.g.start_turn()
	# Representative fixture: four owners and level 0/1/2/3 groups, frozen asset.
	u.g.s.assets[1]={"owner":human,"paid":[80,80,80],"freeze":0}
	u.g.s.assets[3]={"owner":human,"paid":[80,80],"freeze":0}
	u.g.s.assets[5]={"owner":human,"paid":[80,80],"freeze":0}
	u.g.s.assets[7]={"owner":(human+1)%4,"paid":[100],"freeze":0}
	u.g.s.assets[9]={"owner":(human+1)%4,"paid":[],"freeze":0}
	u.g.s.assets[13]={"owner":(human+2)%4,"paid":[],"freeze":110}
	u.g.s.assets[19]={"owner":(human+3)%4,"paid":[140],"freeze":0}
	u.g.s.assets[25]={"owner":(human+2)%4,"paid":[160,160],"freeze":0}
	u.g.s.assets[31]={"owner":(human+3)%4,"paid":[],"freeze":0}
	for i in range(4):u.g.p(i).pos=[1,7,19,0][i]
	u.go("game");u.paused=true;await grab("tabletop-owned")
	var c=u.circuit
	ck(c.tile_art.size()==36 and c.scene_art.size()==18,"all 36 stations have art and 18 full-scene project plates")
	ck(c.tile_polygons.size()==36,"36 full tile hit polygons")
	ck(c.tile_rects[0].size.x>=50 and c.tile_rects[0].size.y>=76 and c.globe_radius<=20,"large rectangular deeds and small globe")
	ck(c.token_bounds.size()==4 and c.flag_cache.size()==4,"flags and token positions")
	var distinct=true
	for a in range(c.token_bounds.size()):
		for b in range(a+1,c.token_bounds.size()):
			if c.token_bounds[a].rect.intersects(c.token_bounds[b].rect):distinct=false
	ck(distinct,"adjacent country pawns do not overlap")
	var prior=u.g.s.players.map(func(q):return q.pos)
	for q in u.g.s.players:q.pos=0
	u.rebuild();await grab("tabletop-four-pawns")
	distinct=true
	for a in range(u.circuit.token_bounds.size()):
		for b in range(a+1,u.circuit.token_bounds.size()):
			if u.circuit.token_bounds[a].rect.intersects(u.circuit.token_bounds[b].rect):distinct=false
	ck(distinct,"four country pawns at same station do not overlap")
	for i in range(4):u.g.p(i).pos=prior[i]
	u.rebuild();await process_frame;await RenderingServer.frame_post_draw;c=u.circuit
	ck(str(texts(u)).contains("YOU · United States"),"personal resources")
	ck(find(u,"Market",false)!=null,"separate market button")
	await tap_station(1,c.tile_rects[1].size.x/2-3)
	ck(u.inspecting and u.selected==1,"tile outer edge taps correctly")
	var t=str(texts(u));ck(t.contains("Dawnseed Farm") and t.contains("Owner: United States") and t.contains("Upgrade level 3") and t.contains("Landing fee: 140 Credits"),"inspector actual ownership level and fee")
	await grab("tabletop-station")
	await tap_station(13,-u.circuit.tile_rects[13].size.x/2+3)
	ck(u.selected==13 and str(texts(u)).contains("FROZEN"),"tile inner edge and frozen status")
	# Verify every full-card center or edge opens its own underlying station.
	var every=true
	for j in range(36):
		await tap_station(j,-u.circuit.tile_rects[j].size.x/2+4)
		if not u.inspecting or u.selected!=j:every=false
	ck(every,"all 36 rectangular station hit areas preserve station identity")
	u.inspecting=false;u.tab="Board";u.g.auction(17);u.g.s.pending.bid=30;u.g.s.pending.leader=(human+1)%4;u.g.s.pending.bidder=human;u.g.p(human).cash=2;u.rebuild();await grab("tabletop-auction")
	u.settings.text=2;u.rebuild();await grab("tabletop-auction130");u.settings.text=0;u.rebuild();await process_frame
	t=str(texts(u));ck(t.contains("You have 2 Credits. Minimum bid: 40 Credits.") and t.contains("short 38 Credits"),"exact affordability explanation")
	var pass_btn=find(u,"PASS AUCTION");var bid=find(u,"Bid 40 Credits · need 38 more")
	ck(pass_btn!=null and not pass_btn.disabled,"Pass always enabled on shortfall")
	ck(bid!=null and bid.disabled,"unaffordable minimum visibly disabled")
	var serial=int(u.g.s.serial)
	if bid!=null:bid.pressed.emit()
	ck(u.g.s.serial==serial,"disabled bid cannot execute")
	u.g.p(human).cash=40;u.rebuild();await process_frame
	var good=find(u,"Bid 40 Credits");var higher=find(u,"Bid 50 Credits · need 10 more")
	ck(good!=null and not good.disabled and higher!=null and higher.disabled,"exact minimum affordable and increments blocked")
	if good!=null:good.pressed.emit()
	ck(int(u.g.s.pending.bid)==40,"legal bid still uses rule dispatcher")
	u.g.start_turn();u.g.s.turn=(human+1)%4;u.g.start_turn();u.rebuild();await process_frame
	ck(str(texts(u)).contains("YOU · United States"),"personal HUD remains on opponent turns")
	u.g.s.turn=human;u.g.start_turn();u.settings.text=2;u.rebuild();await grab("tabletop-text130")
	print("TABLETOP ",n," checks, ",fails," failures")
	quit(1 if fails else 0)
