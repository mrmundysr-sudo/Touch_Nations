extends SceneTree
var ui
var shots=0
var fail=0
func _initialize():call_deferred("run")
func check(v:bool,t:String):
	print("UI ",t," ",v)
	if not v:fail+=1
func grab(n:String):
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if img!=null and not img.is_empty():img.save_png("res://docs/screenshots/"+n+".png");shots+=1
func click(t:String):
	var found=find_button(ui,t)
	if found==null:check(false,"button "+t);return
	found.pressed.emit()
	await process_frame
func find_button(node,t):
	if node is Button and node.text==t and not node.disabled:return node
	for c in node.get_children():
		var b=find_button(c,t)
		if b!=null:return b
	return null
func run():
	ui=load("res://main.tscn").instantiate();root.add_child(ui)
	await process_frame
	ui.go("home");ui.settings.motion=true;await grab("home")
	await click("Tutorial");await click("ROLL DICE");await create_timer(0.8).timeout
	check(ui.g.s.phase=="buy","tutorial lands on open concession")
	await grab("purchase")
	await click("Buy · 120 Credits")
	check(ui.g.owned(0,1),"tutorial acquisition")
	await grab("nation")
	var a=ui.g.legal().filter(func(x):return x.t=="upgrade")
	if a.size()>0:ui.commit(a[0],int(ui.g.s.serial))
	check(ui.g.level(1)==1,"tutorial upgrade")
	ui.tutor=false;ui.setup_count=4;ui.reset_setup();ui.setup_mode=0;ui.setup_seed="1034"
	ui.settings.intro=true;ui.begin_game();ui.paused=true
	for q in ui.g.s.players:q.ai=0
	ui.rebuild()
	await grab("board")
	ui.paused=true;ui.g.auction(3);ui.rebuild();await grab("auction")
	ui.g.management();ui.tab="Nation";ui.rebuild();await grab("research")
	ui.g.p(0).claim=ui.g.s.round;ui.tab="Board";ui.rebuild();await grab("claim")
	ui.g.s.winner=0;ui.g.s.phase="results";ui.go("results");await grab("results")
	print("UI SCREENSHOTS ",shots," failures ",fail)
	quit(1 if fail else 0)
