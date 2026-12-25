extends SceneTree
var u
func _initialize():call_deferred("run")
func run():
	u=load("res://main.tscn").instantiate();root.add_child(u);await process_frame
	u.settings.sound=false;u.settings.motion=true;u.settings.intro=true
	u.g.start([{"name":"United States","ai":2,"color":0},{"name":"Canada","ai":2,"color":1},{"name":"Japan","ai":2,"color":2},{"name":"Brazil","ai":2,"color":3}],0,2764)
	var human=0
	for i in range(4):
		if u.g.p(i).name=="United States":human=i
	var n=0
	while n<1000 and u.g.s.phase!="results":
		if u.g.s.round>=6 and u.g.actor()==human and u.g.s.phase=="roll":break
		var a=u.g.ai_action()
		if a.is_empty() or not u.g.dispatch(a):push_error("Invalid action");quit(1);return
		n+=1
	if u.g.s.phase!="roll" or u.g.actor()!=human:push_error("No midmatch fixture");quit(1);return
	u.g.p(human).ai=0
	u.go("game");u.paused=true
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	var c=u.circuit
	print("LIVE MATCH round ",u.g.s.round,", ",n," actual legal actions, ",u.g.s.assets.filter(func(a):return a.owner>=0).size()," owned tiles")
	root.get_texture().get_image().save_png("res://docs/screenshots/plates-live"+("-wide" if root.size.x>1400 else "")+".png")
	var e=InputEventMouseButton.new();e.pressed=true;e.button_index=MOUSE_BUTTON_LEFT;e.position=c.tile_rects[13].get_center();c._gui_input(e)
	await process_frame;await RenderingServer.frame_post_draw
	if not u.inspecting or u.selected!=13:quit(1);return
	root.get_texture().get_image().save_png("res://docs/screenshots/plates-live-details"+("-wide" if root.size.x>1400 else "")+".png")
	quit()
