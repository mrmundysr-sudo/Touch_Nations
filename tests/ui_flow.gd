extends SceneTree
const G=preload("res://scripts/core/game.gd")
const Store=preload("res://scripts/core/store.gd")
var u
var n=0
var fails=0
func _initialize():call_deferred("run")
func check(b,t):
	n+=1
	if not b:fails+=1;print("FAIL ",t)
func frame():await process_frame
func hit(t):
	var b=find(u,t)
	if b==null:check(false,"find "+t);return
	b.pressed.emit();await process_frame
func find(node,t):
	if node is Button and node.text==t and not node.disabled:return node
	for c in node.get_children():
		var b=find(c,t)
		if b!=null:return b
	return null
func grab(name):
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/screenshots/plates-"+name+".png")
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u)
	await process_frame
	u.settings.sound=false;u.settings.motion=true;u.settings.speed=3;u.settings.intro=true
	u.g.start([{"name":"Canada","ai":0,"color":0},{"name":"Japan","ai":0,"color":1},{"name":"Brazil","ai":0,"color":2},{"name":"Nigeria","ai":0,"color":3}],0,482)
	u.tutor=false;u.go("game");u.paused=true
	await hit("ROLL DICE");check(u.g.s.phase=="move","roll UI")
	# Commit the animation's deterministic move, then force save and reopen between states.
	u.save();var h=G.new();check(Store.load_into(h) and h.s.phase=="move" and h.s.dice==u.g.s.dice,"save pending move");u.g=h;u.rebuild()
	u.commit(u.g.action("move","Move"),int(u.g.s.serial));await frame()
	check(u.g.s.phase!="move","move once after restore")
	u.g.management();u.rebuild();u.tab="Diplomacy";u.rebuild();await hit("Compose trade");check(u.screen=="trade","trade composer visible")
	u.offer_give=u.g.pack(10);u.offer_take=u.g.pack(0,[1,0,0]);var a={"t":"offer","to":u.trade_to,"give":u.offer_give,"take":u.offer_take};u.screen="game";u.commit(a,int(u.g.s.serial));await frame()
	check(u.g.s.phase=="trade" and u.handoff,"multi-human recipient handoff");await hit("Ready");await hit("Accept trade");check(u.g.s.phase=="manage","trade accepted")
	if u.handoff:await hit("Ready")
	u.g.s.phase="card";u.g.s.pending={"deck":"breakthrough","card":3,"depth":0};u.rebuild();await hit("Gain 100 Credits");check(u.g.s.phase=="manage","event choice")
	u.g.p(u.g.active()).cash=0;u.g.p(u.g.active()).r=[0,0,0];u.g.debt(50,-1,[]);u.rebuild();await hit("Auto Resolve");check(u.g.p(u.g.active()).cash==350,"restructuring UI")
	await hit("Pause");await hit("Save & Exit");check(u.screen=="home","save exit");await hit("Continue");check(u.screen=="game" and u.g.p(u.g.active()).cash==350,"continue")
	u.paused=true;u.settings.text=2;u.rebuild();await grab("text130");u.settings.text=0;u.rebuild()
	# Complete the current match through the UI dispatcher using legal actions.
	var steps=0
	while u.g.s.phase!="results" and steps<2000:
		u.handoff=false
		var q=u.g.ai_action()
		if q.is_empty():break
		u.commit(q,int(u.g.s.serial));u.paused=true;steps+=1
		await frame()
	check(u.g.s.phase=="results" and steps<2000,"complete UI-dispatched match")
	if u.g.s.phase=="results":
		await grab("actual-results");var again=G.new();check(Store.load_into(again) and again.s.winner==u.g.s.winner,"result restore");await hit("Play Again");check(u.screen=="setup","Play Again setup")
	print("UI FLOW ",n," failures ",fails," actions ",steps)
	quit(1 if fails else 0)
