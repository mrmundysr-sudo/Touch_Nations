extends Control
const Game=preload("res://scripts/core/game.gd")
const Store=preload("res://scripts/core/store.gd")
const Circuit=preload("res://scripts/ui/circuit.gd")
const NAVY=Color("#10263c")
const PANEL=Color("#17364f")
const CREAM=Color("#f6eacf")
const BRASS=Color("#e9bf69")
const MUTED=Color("#b6c9d0")
var g=Game.new()
var settings={}
var screen="home"
var tab="Board"
var root:VBoxContainer
var body:HBoxContainer
var right:VBoxContainer
var circuit
var selected=0
var timer=0.0
var busy=false
var paused=false
var last_actor=-1
var handoff=false
var setup_count=4
var setup_mode=1
var setup_seed=""
var setup_seats=[]
var tutor=false
var tutorial_step=0
var intro=0
var status=""
var return_screen="home"
var trade_to=1
var offer_give={}
var offer_take={}
var sound_player:AudioStreamPlayer
var scroll_y=0
var move_animation={}
var dice_started=0
var dice_duration=0
var move_until=0
var inspecting=false
var resource_seat=-1
var resource_game_seed=""
var animation_balances=[]
func own_seat():
	if str(g.s.seed)!=resource_game_seed:
		resource_game_seed=str(g.s.seed);resource_seat=-1
	if g.p(g.active()).ai==0:resource_seat=g.active()
	if g.s.phase in ["auction","trade"] and g.p(g.actor()).ai==0:resource_seat=g.actor()
	if resource_seat<0 or resource_seat>=g.s.players.size() or g.p(resource_seat).ai!=0:
		for k in range(g.s.players.size()):
			if g.p(k).ai==0:resource_seat=k;break
	if resource_seat<0:resource_seat=g.active()
	return resource_seat
func moving_visual():return not settings.motion and Time.get_ticks_msec()<move_until
func roll_length():
	if settings.motion:return 40
	if g.p(g.actor()).ai>0:return [850,850,430,40][clampi(int(settings.speed),0,3)]
	return 850
func move_length():
	if settings.motion:return 0
	if g.p(g.actor()).ai>0:return [920,920,460,0][clampi(int(settings.speed),0,3)]
	return 1050
func inspect_station(j:int):
	selected=j;inspecting=true;rebuild()
func open_tab(t:String):
	inspecting=false;tab=t;rebuild()

const PROMPTS=["Your country begins on equal footing. Credits fund projects; Energy, Materials and Knowledge help them grow.","Roll to explore the World Circuit. Doubles award Knowledge, then your turn continues normally.","Secure an open project. Visitors pay its access fee, and crossing the Assembly collects its resources.","Upgrade to strengthen your economy. A complete sector unlocks its highest development level.","Build influence with research, public goals and diplomatic projects.","Reach the leadership target, complete a sector, unlock advanced research, then hold your claim for one full round."]
func _ready():
	settings=Store.settings()
	sound_player=AudioStreamPlayer.new();add_child(sound_player)
	get_tree().root.size_changed.connect(on_resize)
	get_tree().root.min_size=Vector2i(640,360) if not OS.has_feature("mobile") else Vector2i.ZERO
	reset_setup()
	show_splash()
func on_resize():rebuild()
func theme_style():
	var th=Theme.new();var f=ThemeDB.fallback_font
	th.default_font=f;th.default_font_size=[18,21,24][clampi(int(settings.text),0,2)]
	for type in ["Label","Button","CheckButton","OptionButton","LineEdit","SpinBox","RichTextLabel"]:
		th.set_color("font_color",type,CREAM);th.set_color("font_hover_color",type,Color.WHITE);th.set_color("font_pressed_color",type,CREAM);th.set_color("font_disabled_color",type,Color("#8191a0"))
	for k in ["normal","hover","pressed","disabled","focus"]:
		var sb=StyleBoxFlat.new();sb.bg_color=Color("#284a63") if k=="normal" else Color("#43647b") if k=="hover" else Color("#866735") if k=="pressed" else Color("#172c40")
		if settings.contrast:sb.bg_color=Color("#061725") if k!="pressed" else Color("#715820")
		sb.corner_radius_top_left=9;sb.corner_radius_top_right=9;sb.corner_radius_bottom_left=9;sb.corner_radius_bottom_right=9
		sb.set_border_width_all(1);sb.border_color=BRASS if k=="focus" else Color("#49667b");sb.content_margin_left=12;sb.content_margin_right=12;sb.content_margin_top=7;sb.content_margin_bottom=7
		for ty in ["Button","OptionButton","LineEdit"]:th.set_stylebox(k,ty,sb)
	return th
func box(parent:Node,vertical:bool=true):
	var n=VBoxContainer.new() if vertical else HBoxContainer.new()
	n.add_theme_constant_override("separation",10);parent.add_child(n);return n
func label(parent:Node,t:String,n:int=0,color=CREAM):
	var l=Label.new();l.text=t;l.autowrap_mode=TextServer.AUTOWRAP_OFF if parent is HBoxContainer else TextServer.AUTOWRAP_WORD_SMART;l.add_theme_color_override("font_color",color)
	if n>0:l.add_theme_font_size_override("font_size",int(n*[1.0,1.15,1.3][int(settings.text)]))
	parent.add_child(l);return l
func button(parent:Node,t:String,fn:Callable,disabled:bool=false):
	var b=Button.new();b.text=t;b.custom_minimum_size=Vector2(0,48);b.disabled=disabled;b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.pressed.connect(fn);parent.add_child(b);return b
func scroll(parent:Node):
	var sc=ScrollContainer.new();sc.size_flags_vertical=Control.SIZE_EXPAND_FILL;sc.size_flags_horizontal=Control.SIZE_EXPAND_FILL;sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;parent.add_child(sc)
	var v=box(sc);v.size_flags_horizontal=Control.SIZE_EXPAND_FILL;return v
func panel(parent:Node):
	var pc=PanelContainer.new();var sb=StyleBoxFlat.new();sb.bg_color=PANEL if not settings.contrast else Color("#081c2f");sb.set_corner_radius_all(16);sb.set_border_width_all(1);sb.border_color=Color("#426179");sb.content_margin_left=18;sb.content_margin_right=18;sb.content_margin_top=14;sb.content_margin_bottom=14;pc.add_theme_stylebox_override("panel",sb);parent.add_child(pc);return box(pc)
func clear_view():
	if is_instance_valid(root):remove_child(root);root.queue_free()
	root=VBoxContainer.new();root.theme=theme_style();add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,14)
	root.offset_left=18;root.offset_right=-18;root.offset_top=12;root.offset_bottom=-12;root.add_theme_constant_override("separation",10)
func show_splash():
	screen="splash";rebuild()
	get_tree().create_timer(0.8).timeout.connect(func():if screen=="splash":go("home"))
func go(scr:String):
	screen=scr;paused=false;rebuild()
func rebuild():
	if not is_inside_tree() or settings.is_empty():return
	clear_view()
	if size.y>size.x and screen not in ["home","settings","rules","credits","splash"]:
		label(root,"Rotate to landscape",32,BRASS);label(root,"Touch Nations is designed as a tabletop circuit.")
		button(root,"Settings",func():return_screen=screen;go("settings"))
		button(root,"Save & Home",func():save();go("home"))
		return
	match screen:
		"splash":
			label(root,"MUNDY MORNING STUDIOS",26,MUTED);label(root,"TOUCH NATIONS",64,BRASS);label(root,"NEW DAWN",30)
		"home":home()
		"setup":setup()
		"intro":intro_page()
		"game":game_screen()
		"settings":settings_page()
		"rules":rules_page()
		"credits":credits_page()
		"pause":pause_page()
		"trade":trade_page()
		"results":results_page()
		"stations":stations_page()
func home():
	var row=box(root,false);row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var left=panel(row);left.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label(left,"MUNDY MORNING STUDIOS",20,MUTED);label(left,"TOUCH NATIONS",46,BRASS);label(left,"NEW DAWN",28)
	label(left,"One world. A new beginning. Your nation's moment.",24)
	var icon=TextureRect.new();icon.texture=load("res://assets/icon.svg");icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.custom_minimum_size=Vector2(250,250);icon.size_flags_vertical=Control.SIZE_EXPAND_FILL;left.add_child(icon)
	var v=panel(row);v.get_parent().custom_minimum_size.x=410
	label(v,"WORLD ASSEMBLY",24,BRASS)
	button(v,"New Game",func():
		var candidate=Game.new()
		if Store.load_into(candidate) and candidate.s.phase!="results":confirm("Start a new nation? This replaces the current match.",func():reset_setup();go("setup"))
		else:reset_setup();go("setup"))
	var test=Game.new();var valid=Store.load_into(test)
	button(v,"Continue",func():
		if Store.load_into(g):tutor=false;selected=int(g.p(g.active()).pos);last_actor=-1;tab="Board";inspecting=false;resource_seat=-1;move_until=0;move_animation={};dice_duration=0;go("results" if g.s.phase=="results" else "game"),not valid)
	button(v,"Tutorial",start_tutorial)
	button(v,"How to Play",func():return_screen="home";go("rules"))
	button(v,"Settings",func():return_screen="home";go("settings"))
	button(v,"Credits",func():go("credits"))
	if not valid and (FileAccess.file_exists(Store.SLOT) or FileAccess.file_exists(Store.BACKUP)):label(v,"Save could not be read. New Game will replace it only with your confirmation.",16,MUTED)
func reset_setup():
	setup_seats=[]
	for i in range(4):setup_seats.append({"name":["United States","Canada","Japan","Brazil"][i],"color":i,"ai":0 if i==0 else 2})
func option(parent:Node,items:Array,current:int,fn:Callable):
	var o=OptionButton.new();o.size_flags_horizontal=Control.SIZE_EXPAND_FILL;o.custom_minimum_size.y=48
	for t in items:o.add_item(str(t))
	o.select(current);o.item_selected.connect(fn);parent.add_child(o);return o
func setup():
	var top=box(root,false);button(top,"‹ Home",func():go("home"));label(top,"SET UP YOUR SUMMIT",28,BRASS)
	var row=box(root,false);label(row,"Mode")
	option(row,["Quick Summit · 12 rounds / 65","Standard New Dawn · 20 / 80","Grand Era · 30 / 100"],setup_mode,func(i):setup_mode=i)
	label(row,"Seats")
	option(row,["2 nations","3 nations","4 nations"],setup_count-2,func(i):setup_count=i+2;rebuild())
	var v=scroll(root)
	for i in range(setup_count):
		var r=box(v,false);label(r,"Seat %d"%[i+1],20,Circuit.PC[int(setup_seats[i].color)])
		option(r,["Local human","Easy AI","Standard AI","Hard AI"],int(setup_seats[i].ai),func(k):setup_seats[i].ai=k)
		var cs=g.countries.duplicate();cs.append("Custom")
		var index=cs.find(setup_seats[i].name);option(r,cs,index if index>=0 else cs.size()-1,func(k):
			setup_seats[i].name=cs[k] if cs[k]!="Custom" else "My Nation";rebuild())
		if index<0:
			var e=LineEdit.new();e.text=setup_seats[i].name;e.max_length=24;e.custom_minimum_size.x=180;e.text_changed.connect(func(t):setup_seats[i].name=t);r.add_child(e)
		option(r,["Amber / 1","Teal / 2","Coral / 3","Violet / 4"],int(setup_seats[i].color),func(k):
			var old=int(setup_seats[i].color)
			for j in range(4):
				if j!=i and setup_seats[j].color==k:setup_seats[j].color=old
			setup_seats[i].color=k;rebuild())
	var srow=box(root,false);label(srow,"Seed (optional)")
	var e=LineEdit.new();e.placeholder_text="Random seed";e.text=setup_seed;e.text_changed.connect(func(t):setup_seed=t);srow.add_child(e)
	button(root,"Begin New Dawn",begin_game)
func begin_game():
	var names=[];var n=0
	for i in range(setup_count):
		var q=setup_seats[i];q.name=str(q.name).strip_edges()
		if q.name.length()<2 or q.name in names:status="Choose distinct country names of 2–24 characters.";popup(status);return
		names.append(q.name)
		if q.ai==0:n+=1
	if n==0:popup("Choose at least one local human.");return
	g.start(setup_seats.slice(0,setup_count),setup_mode,int(setup_seed) if setup_seed.is_valid_int() else int(Time.get_unix_time_from_system()*1000)%2147483647)
	tutor=false;tab="Board";selected=0;last_actor=-1;handoff=false;inspecting=false;resource_seat=-1;move_until=0;move_animation={};dice_duration=0
	save()
	if not settings.intro:intro=0;go("intro")
	else:go("game")
func intro_page():
	label(root,["A LEVEL BEGINNING","A WORLD OF OPPORTUNITY","ONLY ONE SUPERPOWER"][intro],36,BRASS)
	label(root,["The old world measured power by what nations could take. The New Dawn Charter offers a different contest: what can yours build? Every nation begins with the same treasury, the same supplies, and one open road. Beyond your capital lie the projects that will shape a new age. Build wisely. Bargain boldly. Become the nation the world cannot do without.","Secure projects and turn resources into influence.","Complete your network and claim global leadership."][intro],28)
	button(root,"Next" if intro<2 else "Begin",func():
		intro+=1
		if intro>=3:settings.intro=true;Store.write_settings(settings);go("game")
		else:rebuild())
	button(root,"Skip Introduction",func():settings.intro=true;Store.write_settings(settings);go("game"))
func start_tutorial():
	tutor=true;tutorial_step=0
	g.start([{"name":"Your nation","color":0,"ai":0},{"name":"Assembly partner","color":1,"ai":2}],0,524)
	# Explicit fixed teaching case: human acts first, move to an open project.
	if g.p(0).ai!=0:
		var q=g.s.players[0];g.s.players[0]=g.s.players[1];g.s.players[1]=q
	var old=g.rng.state;var d=g.rng.randi_range(1,6)+g.rng.randi_range(1,6);g.rng.state=old
	g.p(0).pos=posmod(1-d,36);g.s.rng=str(old)
	tab="Board";selected=int(g.p(0).pos);last_actor=-1;handoff=false;inspecting=false;resource_seat=0;move_until=0;move_animation={};dice_duration=0;go("game")
func save():
	if not tutor and not g.s.is_empty():Store.save(g.snapshot())
func play_sfx(t:String):
	if not settings.sound:return
	# Original nonmelodic one-shot noise, created in-engine and not music.
	var wav=AudioStreamWAV.new();wav.format=AudioStreamWAV.FORMAT_16_BITS;wav.mix_rate=22050;wav.stereo=false
	var data=PackedByteArray();var length=1600 if t=="roll" else 960
	var r=RandomNumberGenerator.new();r.seed=551+int(g.s.serial)
	for i in range(length):
		var env=1.0-float(i)/length
		var v=int((r.randf_range(-1,1)*0.6+sin(i*0.037)*0.4)*env*12000);data.append(v&255);data.append((v>>8)&255)
	wav.data=data;sound_player.stream=wav;sound_player.play()
func commit(a:Dictionary,id:int):
	if busy or handoff or g.s.phase=="results" or moving_visual():return
	# A physical roll always finishes its presentation before a manual/automatic move.
	if a.t=="move" and not settings.motion and dice_started>0 and Time.get_ticks_msec()-dice_started<dice_duration:return
	busy=true;var old=g.actor();var prior=int(g.p(g.active()).pos);var mover=g.active();var duration=move_length();var roll_time=roll_length()
	var pre=[]
	if a.t in ["move","card"]:
		for k in range(g.s.players.size()):
			var q=g.p(k);pre.append({"name":q.name,"color":q.color,"cash":q.cash,"r":q.r.duplicate(),"p":q.p,"lp":g.score(k)})
	if g.dispatch(a,id):
		if g.p(old).ai==0:inspecting=false
		if a.t=="roll":dice_started=Time.get_ticks_msec();dice_duration=roll_time
		play_sfx(str(a.t));save()
		if a.t=="roll":tab="Board"
		if a.t=="move" or (a.t=="card" and int(g.p(mover).pos)!=prior):
			selected=int(g.p(mover).pos)
			var steps=int(g.s.dice[0])+int(g.s.dice[1]) if a.t=="move" else -3
			move_animation={"seat":mover,"from":prior,"steps":steps,"start":Time.get_ticks_msec(),"duration":duration}
			move_until=Time.get_ticks_msec()+duration
			animation_balances=pre
			dice_started=0
		if settings.haptic and OS.has_feature("mobile") and a.t in ["roll","buy","upgrade","accept"]:Input.vibrate_handheld(24)
		if a.t in ["buy","upgrade","research","dip","accept","end"]:tab="Board" if a.t=="end" else tab
		if tutor:
			if a.t=="roll":tutorial_step=1
			if a.t=="move":tutorial_step=2
			if a.t=="buy":tutorial_step=3;tab="Nation"
			if a.t=="upgrade":
				tutorial_step=4
				g.s.assets[3].owner=1
				g.debt(g.fee(3),1,[])
				tab="Nation"
				status="Example access fee paid to the Assembly partner."
			if a.t=="research" or a.t=="dip":tutorial_step=5
		if g.s.phase=="results":screen="results"
		else:
			var humans=0
			for q in g.s.players:
				if q.ai==0:humans+=1
			if g.actor()!=old and g.p(g.actor()).ai==0:
				inspecting=false
				if humans>1:handoff=true
		timer=0.0
	busy=false;rebuild()
func _process(dt):
	if screen!="game" or paused or handoff or busy or g.s.is_empty():return
	if move_until>0:
		if moving_visual():return
		move_until=0;animation_balances=[];timer=0;rebuild()
	timer+=dt
	if g.s.phase=="move":
		if timer>=float(dice_duration if dice_duration>0 else roll_length())/1000.0:commit(g.action("move","Move"),int(g.s.serial))
	elif g.p(g.actor()).ai>0:
		if timer>=[0.0,0.32,0.16,0.0][clampi(int(settings.speed),0,3)]:
			var a=g.ai_action()
			if not a.is_empty():commit(a,int(g.s.serial))
func game_screen():
	var h=box(root,false);label(h,"TOUCH NATIONS",21,BRASS)
	label(h,"Round %d/%d  ·  Goal %d LP"%[g.s.round,g.s.limit,g.s.target],18)
	var spacer=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;h.add_child(spacer)
	if g.p(g.actor()).ai>0:
		var skip=button(h,"Fast AI",func():settings.speed=3;Store.write_settings(settings);timer=99;move_until=0;move_animation={};animation_balances=[];dice_duration=40;rebuild());skip.size_flags_horizontal=Control.SIZE_SHRINK_END
	var pause_btn=button(h,"Pause",func():go("pause"));pause_btn.size_flags_horizontal=Control.SIZE_SHRINK_END;pause_btn.custom_minimum_size.x=100
	var seats=box(root,false);seats.add_theme_constant_override("separation",6)
	for i in range(g.s.players.size()):
		var p=g.p(i);var q=panel(seats);q.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL;q.add_theme_constant_override("separation",3)
		var sb=StyleBoxFlat.new();sb.bg_color=Color("#28465e") if i==g.actor() else PANEL;sb.set_corner_radius_all(9);sb.set_border_width_all(2 if i==g.actor() else 1);sb.border_color=Circuit.PC[int(p.color)] if i==g.actor() else Color("#39556b")
		sb.content_margin_left=8;sb.content_margin_right=8;sb.content_margin_top=5;sb.content_margin_bottom=5;q.get_parent().add_theme_stylebox_override("panel",sb)
		var title_row=box(q,false);title_row.add_theme_constant_override("separation",5)
		var badge_path="res://assets/flags/"+str(p.name).replace(" ","_")+".svg"
		if ResourceLoader.exists(badge_path):
			var badge=TextureRect.new();badge.texture=load(badge_path);badge.custom_minimum_size=Vector2(32,20);badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;badge.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;title_row.add_child(badge)
		var nm=label(title_row,("%s "%("▶" if i==g.actor() else ""))+str(p.name),16,Circuit.PC[int(p.color)])
		nm.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;nm.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var view=animation_balances[i] if moving_visual() and animation_balances.size()>i else {"cash":p.cash,"lp":g.score(i)}
		label(q,"%dC · %d LP%s"%[view.cash,view.lp," ◆ CLAIM" if p.claim>0 else ""],16)
	if handoff:
		label(root,"Pass the device to "+str(g.p(g.actor()).name),34,BRASS)
		button(root,"Ready",func():handoff=false;timer=0;rebuild());return
	if tutor:label(root,"Mira Vale · Tutorial %d/6  •  "%[tutorial_step+1]+PROMPTS[tutorial_step],16,BRASS)
	body=box(root,false);body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",8)
	var lp=panel(body);lp.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL;lp.get_parent().size_flags_stretch_ratio=1.65
	lp.add_theme_constant_override("separation",4)
	# The ring gets the whole left workspace rather than sharing a navigation row.
	circuit=Circuit.new();circuit.g=g;circuit.focus=selected;circuit.animation=move_animation;circuit.reduced=settings.motion;circuit.dice_start=dice_started;circuit.dice_duration=dice_duration;circuit.custom_minimum_size=Vector2(380,280);circuit.size_flags_horizontal=Control.SIZE_EXPAND_FILL;circuit.size_flags_vertical=Control.SIZE_EXPAND_FILL;lp.add_child(circuit);circuit.selected.connect(inspect_station)
	var you=own_seat();var q=animation_balances[you] if moving_visual() and animation_balances.size()>you else g.p(you)
	var tray=box(lp,false);tray.name="PersonalResourceTray";tray.add_theme_constant_override("separation",8)
	var owner_label=label(tray,"YOU · "+str(q.name),17,Circuit.PC[int(q.color)]);owner_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;owner_label.clip_text=true
	label(tray,"%dC     E %d   M %d   K %d   P %d"%[q.cash,q.r[0],q.r[1],q.r[2],q.p],19,BRASS)
	var inc=g.income(you);label(lp,"Your next Assembly: +%dC  +%dE  +%dM  +%dK"%[inc.c,inc.r[0],inc.r[1],inc.r[2]],15,MUTED)
	right=panel(body);right.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL;right.get_parent().size_flags_stretch_ratio=1.0
	right.add_theme_constant_override("separation",6)
	var nav1=box(right,false);nav1.add_theme_constant_override("separation",5)
	for t in ["Board","Nation","Market"]:button(nav1,t,func():open_tab(t),not inspecting and t==tab)
	var nav2=box(right,false);nav2.add_theme_constant_override("separation",5)
	var diplomacy_tab=button(nav2,"Diplomacy",func():open_tab("Diplomacy"),not inspecting and tab=="Diplomacy");diplomacy_tab.add_theme_font_size_override("font_size",mini(21,int(root.theme.default_font_size)))
	button(nav2,"Log",func():open_tab("Chronicle"),not inspecting and tab=="Chronicle")
	button(nav2,"Stations",func():go("stations"))
	label(right,str(g.p(g.actor()).name).to_upper()+" · "+("MOVING…" if moving_visual() else phase_name()),19,BRASS)
	if int(g.s.headline)>=0:label(right,"HEADLINE · "+g.headlines[int(g.s.headline)],15,MUTED)
	var v=scroll(right)
	if inspecting:
		label(v,"STATION DETAILS",16,BRASS);station_card(v,selected)
		button(v,"Back to turn",func():inspecting=false;rebuild())
	elif moving_visual():
		if g.s.dice.size()==2:label(v,"Dice %d + %d · %d stations"%[g.s.dice[0],g.s.dice[1],g.s.dice[0]+g.s.dice[1]],23,BRASS)
		label(v,"Travelling to "+str(g.board[int(g.p(g.active()).pos)].name),20)
	elif g.s.phase not in ["roll","manage"]:
		if tab=="Market" and g.s.phase!="move":market_panel(v)
		else:mandatory(v)
	else:
		match tab:
			"Board":board_panel(v)
			"Nation":nation(v)
			"Market":market_panel(v)
			"Diplomacy":diplomacy(v)
			"Chronicle":chronicle(v)
	if moving_visual():button(right,"Moving · please wait",func():pass,true)
	elif g.s.phase=="auction":
		var bid_serial=int(g.s.serial)
		button(right,"PASS AUCTION",func():commit(g.action("pass","Pass"),bid_serial),g.p(g.actor()).ai>0)
	elif g.s.phase=="manage":
		button(right,"END TURN",func():commit(g.action("end","End Turn"),int(g.s.serial)),g.p(g.actor()).ai>0)
	elif g.s.phase=="roll":
		button(right,"ROLL DICE",func():commit(g.action("roll","Roll dice"),int(g.s.serial)),g.p(g.actor()).ai>0)
	else:button(right,"End Turn · resolve first",func():pass,true)
	if tutor and tutorial_step>=5:button(right,"Finish tutorial",func():tutor=false;go("home"))
func phase_name():
	return {"roll":"READY TO ROLL","move":"ROLLING DICE","buy":"OPEN CONCESSION","auction":"WORLD AUCTION","debt":"DEBT RECOVERY","waiver":"ACCESS FEE","assembly":"ASSEMBLY","card":"WORLD EVENT","choice":"DELEGATION CHOICE","trade":"TRADE OFFER","manage":"DEVELOP YOUR NATION"}.get(g.s.phase,g.s.phase)
func station_card(v:Node,j:int):
	var b=g.board[j];var a=g.s.assets[j]
	label(v,"%02d  ·  %s"%[j,b.name],25,CREAM)
	if b.kind in ["project","gateway"]:
		var owner="Unowned" if a.owner<0 else str(g.p(int(a.owner)).name)
		label(v,("Gateway" if b.kind=="gateway" else g.GROUPS[int(b.group)])+"  ·  Owner: "+owner,20,BRASS)
		label(v,"Price %dC  ·  %s %dC%s"%[b.price,"Access fee" if a.owner>=0 else "Base fee if bought",g.fee(j) if a.owner>=0 else (25 if b.kind=="gateway" else b.fee),"  ·  FROZEN" if a.freeze>0 else ""])
		if b.kind=="gateway":label(v,"Upgrade level: not applicable (gateway)",18,MUTED)
		if b.kind=="project":label(v,"Upgrade level %d (effective %d)  ·  Produce %d%s on crossing"%[g.level(j),g.effective(j),0 if a.freeze>0 else 1+g.effective(j),g.RES[int(b.resource)]],18,MUTED)
	else:
		label(v,"Public station · Owner: World Assembly",18,BRASS)
		label(v,"Upgrade level: not applicable · No concession access fee",17,MUTED)
		label(v,{"assembly":"180C, Energy, Materials and project production on a normal crossing. Landing: one discounted research action.","dispatch":"Draw a Dispatch event.","breakthrough":"Draw a Breakthrough event.","market":"Two extra exchange units this turn.","tax":"70C contribution.","grant":"100C or two resources.","inspection":"50C or 1K.","expo":"60C + 1K for 4P or 40C."}.get(b.kind,""),19)
func actions(v:Node,types:Array=[],exclude:Array=[]):
	var serial=int(g.s.serial)
	for a in g.legal():
		if (types.is_empty() or a.t in types) and not a.t in exclude:
			button(v,a.label,func():commit(a,serial),g.p(g.actor()).ai>0 or moving_visual())
func board_panel(v:Node):
	station_card(v,selected)
	label(v,"Public goals",21,BRASS)
	var descriptions=["2 active Energy","All 3 active Harvest","2 Industry at L1+","2 active gateways","Any research II","2 Culture at L1+","4 different sectors","3 projects at L2+"]
	for j in range(mini(3,g.s.goals.size())):
		var id=int(g.s.goals[j]);label(v,str(g.goals[id])+" · "+descriptions[id],17,MUTED)
	if g.s.dice.size()==2:label(v,"Last dice  %d + %d"%g.s.dice,24,BRASS)
	label(v,"Market · %d exchange units available"%g.s.caps.market,16,MUTED)
func market_panel(v:Node):
	label(v,"RESOURCE MARKET",24,BRASS)
	label(v,"Buy Energy / Materials 50C · Knowledge 70C. Sell 20C / 20C / 30C.",17,MUTED)
	label(v,"%d exchange units remaining"%g.s.caps.market,20)
	if g.s.phase not in ["roll","manage"] or g.p(g.actor()).ai>0:
		label(v,"Available during your turn before rolling or during management. Resolve the current action first.",17,MUTED)
		button(v,"Back to turn",func():open_tab("Board"))
	else:
		actions(v,["market_buy","market_sell"])
		if g.s.phase=="manage":
			label(v,"Liquidate supplies (no exchange cap)",18,BRASS);actions(v,["sell"])
		button(v,"Back to board",func():open_tab("Board"))
func mandatory(v):
	var i=g.active()
	match g.s.phase:
		"move":
			label(v,"Watch the dice settle on the board.",23,BRASS);label(v,"The token will move one station at a time.",18);return
		"buy":
			station_card(v,int(g.s.pending.station));label(v,"Acquisition gives +2 project / gateway LP, before cash and sector changes.",17,MUTED)
		"auction":
			auction_panel(v);return
		"debt":
			label(v,"Amount owed: %dC"%g.s.pending.amount,28,BRASS);label(v,"To "+("Treasury" if g.s.pending.to<0 else str(g.p(int(g.s.pending.to)).name))+"  ·  Available %dC"%g.p(i).cash)
			label(v,"Sell supplies, downgrade projects or freeze concessions. If still short, Civic Restructuring forgives debt, returns assets, resets cash to 350C and removes up to 8P.",18,MUTED)
		"waiver":label(v,"Access charge %dC to %s"%( [g.s.pending.fee,g.p(int(g.s.pending.to)).name]),26)
		"assembly":label(v,"Assembly research discount: 50C",24,BRASS)
		"choice":label(v,g.board[int(g.p(i).pos)].name,26)
		"card":
			var d=g.cards[g.s.pending.deck][int(g.s.pending.card)]
			label(v,d.name,29,BRASS);label(v,d.story,21);label(v,card_outcome(),20)
		"trade":
			label(v,"Offer from "+str(g.p(i).name),24);label(v,"Receive: "+pack_text(g.s.pending.give));label(v,"Give: "+pack_text(g.s.pending.take))
	actions(v)
func auction_panel(v:Node):
	var a=g.s.pending;var bidder=g.actor();var cash=int(g.p(bidder).cash);var ai=g.p(bidder).ai>0
	var minimum=20 if int(a.bid)==0 else int(a.bid)+10
	var name=str(g.p(bidder).name)+" has" if ai else "You have"
	label(v,"%s %dC. Minimum bid: %dC."%[name,cash,minimum],22,BRASS if cash>=minimum else Color("#ffd3a2"))
	if cash<minimum:
		label(v,"Cannot bid · short %dC. Pass to continue."%(minimum-cash),19,Color("#ffd3a2"))
	label(v,"%s · Standing bid %dC"%[g.board[int(a.station)].name,a.bid],19)
	if a.leader>=0:label(v,"Leading: "+str(g.p(int(a.leader)).name),17,MUTED)
	var serial=int(g.s.serial);var allowed={}
	for q in g.legal():
		if q.t=="bid":allowed[int(q.v)]=q
	var amounts=[20] if int(a.bid)==0 else [minimum,int(a.bid)+20,int(a.bid)+50]
	for amount in amounts:
		var price=int(amount)
		var legal=allowed.has(price)
		var suffix=" · need %dC more"%(price-cash) if cash<price else ""
		button(v,"Bid %dC%s"%[price,suffix],func():
			if allowed.has(price):commit(allowed[price],serial),not legal or ai or moving_visual())
	label(v,"Pass exits the auction. Last remaining bidder wins. %d eligible."%a.eligible.size(),16,MUTED)
	station_card(v,int(a.station))
func card_outcome():
	var c=int(g.s.pending.card)
	if g.s.pending.deck=="dispatch":return ["+100C","Pay 60C","+2M","+2E","+1K","Fee waiver; duplicate +30C","Lose 1M or pay 25C","Lose 1E or pay 25C","Pay other nations 20C each","+2P","+60C & 2 extra market units","Move backward 3, resolve destination"][c]
	return ["+3E","+3M","+2K","100C or 3P","60C+1M for 4P or 1K","Lose 1K or pay 30C","+3P","+120C","Every nation +1K; you +1P","+1E +1M +1K","+80C +1K","1E+1K for 5P or 50C"][c]
func nation(v:Node):
	var i=g.active();label(v,"Leadership · %d LP"%g.score(i),25,BRASS)
	label(v," · ".join(g.breakdown(i).keys().map(func(k):return "%s %s"%[k,g.breakdown(i)[k]])),16,MUTED)
	if g.p(i).claim>0:label(v,"Hold your lead until the end of next round.",20,BRASS)
	label(v,"Research tree  ·  %d action remaining"%g.s.caps.research,21,BRASS)
	for k in range(3):
		label(v,"%s   %s"%[g.TECH[k],["—","I","II"][int(g.p(i).tech[k])]],20)
	actions(v,["research"])
	label(v,"Development  ·  %d upgrades left"%g.s.caps.up,21,BRASS)
	for group in range(6):
		label(v,g.GROUPS[group]+"   %d / 3"%g.group_count(i,group),20,Circuit.GC[group])
		for j in range(1,36,2):
			if int(g.board[j].group)==group and g.owned(i,j,false):label(v,"%s · L%d · %dC fee%s"%[g.board[j].name,g.level(j),g.fee(j)," · frozen" if g.s.assets[j].freeze>0 else ""],17)
	actions(v,["upgrade","down","freeze","unfreeze"])
func diplomacy(v:Node):
	label(v,"Diplomatic projects",25,BRASS);label(v,"Aid Mission +3P • Cultural Broadcast +3P • Goodwill Corridor waives up to 100C.",18)
	if g.p(g.active()).waiver:label(v,"Fee waiver held",18,BRASS)
	actions(v,["dip"])
	if g.s.phase=="manage":button(v,"Compose trade",func():trade_to=(g.active()+1)%g.s.players.size();offer_give=g.pack();offer_take=g.pack();go("trade"),g.s.caps.trade<=0 or g.p(g.actor()).ai>0)
	else:label(v,"Trade and diplomatic actions unlock after landing.",18,MUTED)
func chronicle(v):
	label(v,"CHRONICLE · Seed "+str(g.s.seed),20,BRASS)
	for j in range(g.s.log.size()-1,maxi(-1,g.s.log.size()-201),-1):label(v,str(g.s.log[j]),16)
func pack_text(b):return "%dC · %dE %dM %dK%s"%[b.c,b.r[0],b.r[1],b.r[2]," · "+", ".join(b.j.map(func(j):return g.board[int(j)].name)) if not b.j.is_empty() else ""]
func number(parent,txt:String,start:int,maxval:int,step:int,cb:Callable):
	var row=box(parent,false);label(row,txt,17)
	var sp=SpinBox.new();sp.min_value=0;sp.max_value=maxval;sp.step=step;sp.value=start;sp.custom_minimum_size=Vector2(130,48);sp.value_changed.connect(cb);row.add_child(sp)
func trade_page():
	var i=g.active();label(root,"DEVELOPMENT EXCHANGE",28,BRASS)
	var row=box(root,false);label(row,"Partner");var names=[];var ids=[]
	for k in range(g.s.players.size()):
		if k!=i:names.append(g.p(k).name);ids.append(k)
	option(row,names,ids.find(trade_to),func(k):trade_to=ids[k];offer_take=g.pack();rebuild())
	var h=box(root,false);h.size_flags_vertical=Control.SIZE_EXPAND_FILL
	for side in [0,1]:
		var own=i if side==0 else trade_to;var pack=offer_give if side==0 else offer_take
		var v=scroll(h);label(v,"YOU GIVE" if side==0 else "YOU RECEIVE",21,BRASS)
		number(v,"Credits",int(pack.c),int(g.p(own).cash),10,func(n):pack.c=int(n))
		for k in range(3):number(v,g.RES[k],int(pack.r[k]),int(g.p(own).r[k]),1,func(n):pack.r[k]=int(n))
		for j in range(36):
			if g.owned(own,j,false):
				var c=CheckButton.new();c.text="%s · L%d%s"%[g.board[j].name,g.level(j)," frozen" if g.s.assets[j].freeze>0 else ""];c.button_pressed=j in pack.j;c.custom_minimum_size.y=48
				c.toggled.connect(func(on):
					if on and pack.j.size()<3:pack.j.append(j)
					elif not on:pack.j.erase(j)
					else:c.set_pressed_no_signal(false))
				v.add_child(c)
	button(root,"Review offer",func():
		var a={"t":"offer","to":trade_to,"give":offer_give,"take":offer_take}
		if not g.valid_trade(a):popup("Both sides must offer value; validate amounts and ownership.");return
		var old=g.snapshot();var pre=[g.score(i),g.score(trade_to)];g.apply_trade(a);var post=[g.score(i),g.score(trade_to)];g.restore(old)
		confirm("Give "+pack_text(offer_give)+"\nReceive "+pack_text(offer_take)+"\nLeadership: %d → %d; partner %d → %d. Projects retain upgrades/freeze; group fees can change."%[pre[0],post[0],pre[1],post[1]],func():screen="game";commit(a,int(g.s.serial))))
	button(root,"Cancel",func():go("game"))
func stations_page():
	var h=box(root,false);button(h,"‹ Board",func():go("game"));label(h,"WORLD CIRCUIT · 36 stations",27,BRASS)
	var v=scroll(root)
	for j in range(36):
		var a=g.s.assets[j]
		button(v,"%02d  %s%s"%[j,g.board[j].name," · "+str(g.p(int(a.owner)).name) if a.owner>=0 else ""],func():selected=j;inspecting=true;tab="Board";go("game"))
func pause_page():
	label(root,"SUMMIT PAUSED",36,BRASS)
	button(root,"Resume",func():go("game"))
	button(root,"Save & Exit",func():save();go("home"))
	button(root,"Rules",func():return_screen="pause";go("rules"))
	button(root,"Settings",func():return_screen="pause";go("settings"))
	button(root,"Abandon match",func():confirm("Abandon this match and clear its save?",func():if not tutor:Store.clear();go("home")))
func settings_page():
	label(root,"SETTINGS",36,BRASS);var v=scroll(root)
	for k in ["sound","haptic","motion","contrast","advisor"]:
		var c=CheckButton.new();c.text={"sound":"Sound effects","haptic":"Haptics","motion":"Reduced motion","contrast":"High contrast","advisor":"Advisor tips"}[k];c.button_pressed=settings[k];c.custom_minimum_size.y=48
		c.toggled.connect(func(b):settings[k]=b;Store.write_settings(settings));v.add_child(c)
	label(v,"AI animation speed");option(v,["1×","2×","Instant"],clampi(int(settings.speed)-1,0,2),func(k):settings.speed=k+1;Store.write_settings(settings))
	label(v,"Text size");option(v,["100%","115%","130%"],int(settings.text),func(k):settings.text=k;Store.write_settings(settings);rebuild())
	button(root,"Done",func():go(return_screen))
func rules_page():
	label(root,"THE NEW DAWN CHARTER",32,BRASS);var v=scroll(root)
	label(v,FileAccess.get_file_as_string("res://data/rules.txt"),18)
	button(root,"Back",func():go(return_screen))
func credits_page():
	label(root,"MUNDY MORNING STUDIOS",34,BRASS);label(root,"Touch Nations · New Dawn\nOriginal game design and code-drawn artwork\nGodot Engine (MIT)\nOriginal nonmelodic procedural effects\nNo accounts, no ads, no network.",24)
	button(root,"Home",func():go("home"))
func results_page():
	label(root,"THE WORLD’S SOLE SUPERPOWER",38,BRASS);label(root,str(g.p(int(g.s.winner)).name),38)
	label(root,"Leadership claim upheld" if g.s.early else "World Leadership Vote",22,MUTED)
	var v=scroll(root)
	for i in g.rank_order():
		label(v,"%s   ·   %d LP  ·  %dC  ·  %dP"%[g.p(i).name,g.score(i),g.p(i).cash,g.p(i).p],25,Circuit.PC[int(g.p(i).color)])
		label(v," · ".join(g.breakdown(i).keys().map(func(k):return "%s %s"%[k,g.breakdown(i)[k]])),17)
		for m in g.p(i).milestones.slice(maxi(0,g.p(i).milestones.size()-3)):label(v,"• "+str(m),16,MUTED)
	var row=box(root,false);button(row,"Play Again",func():reset_setup();go("setup"));button(row,"Home",func():go("home"))
func popup(msg:String):
	var d=AcceptDialog.new();d.dialog_text=msg;d.title="World Assembly";add_child(d);d.popup_centered(Vector2i(580,250));d.confirmed.connect(d.queue_free);d.canceled.connect(d.queue_free)
func confirm(msg:String,fn:Callable):
	var d=ConfirmationDialog.new();d.dialog_text=msg;d.title="Confirm";add_child(d);d.confirmed.connect(func():d.queue_free();fn.call());d.canceled.connect(d.queue_free);d.popup_centered(Vector2i(650,300))
func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:save()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen=="game":go("pause")
		elif screen in ["trade","stations"]:go("game")
		elif screen=="pause":go("game")
		elif screen in ["settings","rules"]:go(return_screen)
		elif screen!="home":go("home")
