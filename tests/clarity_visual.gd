extends SceneTree
const G=preload("res://scripts/core/game.gd")
const X=preload("res://scripts/ui/explain.gd")
const Store=preload("res://scripts/core/store.gd")
var u
var checks=0
var failures=0
func ck(ok,why):
	checks+=1
	if not ok:failures+=1;print("FAIL ",why)
func _initialize():call_deferred("run")
func find(node,t):
	if node is Button and node.text==t and not node.disabled:return node
	for child in node.get_children():
		var b=find(child,t)
		if b!=null:return b
	return null
func texts(node):
	var all=[]
	if node is Label or node is Button:all.append(node.text)
	for c in node.get_children():all.append_array(texts(c))
	return all
func has(t):return " ".join(texts(u)).contains(t)
func frame():
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
func grab(name):
	await frame()
	root.get_texture().get_image().save_png("res://docs/screenshots/clarity-"+name+("-wide" if root.size.x>1400 else "")+".png")
func hit(t):
	var b=find(u,t)
	ck(b!=null,"button "+t)
	if b!=null:b.pressed.emit()
	await frame()
func fixture():
	u.g.start([{"name":"United States","color":0,"ai":0},{"name":"Canada","color":1,"ai":0},{"name":"Japan","color":2,"ai":0},{"name":"Brazil","color":3,"ai":0}],1,423)
	u.g.s.goals=[]
	u.g.s.round=19;u.g.s.turn=3;u.g.management()
	for i in range(4):
		var q=u.g.p(i);q.pos=4+i*7;q.p=15+i;q.cash=1200+i*40
	u.g.p(0).p=60;u.g.p(0).cash=2000;u.g.p(0).tech=[2,0,0];u.g.p(0).claim=18
	u.g.p(1).p=80;u.g.p(1).cash=2000
	for j in [1,3,5]:u.g.s.assets[j].owner=0
	u.g.s.assets[11].owner=3;u.g.s.assets[17].owner=2
	u.g.s.assets[24].owner=3
	u.g.s.headline=2;u.selected=11;u.tab="Board";u.inspecting=false
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u);await frame()
	u.settings.sound=false;u.settings.motion=true;u.settings.intro=true
	fixture();u.go("game");u.paused=true;await frame()
	ck(has("WIN POSSIBLE THIS ROUND") and has("1 turn left this round"),"persistent claim warning")
	ck(has("Credits") and has("Energy") and has("Materials") and has("Knowledge") and has("Prestige"),"named HUD resources")
	ck(u.circuit.tile_rects.size()==36 and u.circuit.owner_badges.size()==6,"current artwork and ownership retained")
	ck(has("Aurora Power Plant") and has("Landing fee: 22 Credits") and has("Next upgrade costs"),"project detail fee discount and upgrade")
	var btn=find(u,"Standings & Goal")
	ck(btn!=null and btn.size.x>=200 and btn.get_global_rect().end.x<root.size.x,"goal button readable")
	await grab("live-warning")
	await hit("Standings & Goal");ck(u.screen=="standings" and has("83/80") and has("90/80") and has("Can win at this round's end"),"live goal and threat information")
	await grab("standings")
	u.settings.text=2;u.rebuild();await grab("standings130")
	await hit("Back to board");ck(u.g.s.round==19 and u.g.s.turn==3,"standings read-only")
	u.paused=true;await grab("board130")
	u.settings.text=0;u.g.s.phase="card";u.g.s.pending={"deck":"dispatch","card":6,"depth":0};u.g.p(3).r[1]=0;u.rebuild();await frame()
	ck(has("Supply Snag") and has("Pay 25 Credits instead"),"visible exact conditional event")
	await grab("event")
	await hit("Continue");ck(u.g.s.phase=="manage","event resolves")
	fixture();u.rebuild();await frame();u.save()
	var restored=G.new();ck(Store.load_into(restored) and restored.s.round==19 and restored.p(0).claim==18,"resume impending finish")
	u.g=restored;u.rebuild();await hit("END TURN")
	ck(u.screen=="results" and u.g.s.early and u.g.s.winner==0 and has("Why the game ended") and has("Only "+str(u.g.p(0).name)) and has("BY POINTS"),"winner not confused with points order")
	await grab("claim-result")
	u.settings.text=2;u.rebuild();await grab("claim-result130")
	var result=G.new();ck(Store.load_into(result) and result.s.winner==0 and result.s.early,"result survives reload")
	fixture();u.g.s.round=20;u.g.p(0).claim=0;u.settings.text=0;u.go("game");u.paused=true;await frame()
	ck(has("FINAL ROUND") and has("1 turn left"),"final-round warning")
	await grab("final-warning")
	await hit("END TURN")
	ck(u.screen=="results" and not u.g.s.early and u.g.s.winner==1 and has("World Leadership Vote") and has("90 vs 83"),"final score victory explained")
	await grab("vote-result")
	var again=G.new();ck(Store.load_into(again) and again.s.winner==1,"final vote survives save")
	await hit("Play Again");ck(u.screen=="setup" and has("Early win"),"setup explains victory target")
	await grab("setup")
	print("CLARITY VISUAL ",checks," checks failures ",failures)
	quit(1 if failures else 0)
