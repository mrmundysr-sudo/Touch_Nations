extends Control
const Game=preload("res://scripts/core/game.gd")
const Store=preload("res://scripts/core/store.gd")
const Circuit=preload("res://scripts/ui/circuit.gd")
const Explain=preload("res://scripts/ui/explain.gd")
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

const PROMPTS=["Your country begins on equal footing. Credits fund projects; Energy, Materials and Knowledge help them grow.","Roll to explore the World Circuit. Doubles award Knowledge, then your turn continues normally.","Buy a project. Other countries pay its landing fee, and passing the Assembly collects resources.","Upgrade to strengthen your economy. A complete sector unlocks its highest development level.","Build influence with research, public goals and diplomatic projects.","Reach the points target, own all three operating projects in a group, finish level 2 research, then hold the claim through the next round end."]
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
		"standings":standings_page()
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
	option(row,["Quick · 12 rounds / 65 points","Standard · 20 rounds / 80 points","Grand · 30 rounds / 100 points"],setup_mode,func(i):setup_mode=i;rebuild())
	label(root,"Early win: reach %d points, own 3 active projects in one group, finish level 2 research, then hold through the next round. If no claim survives, highest score wins after round %d."%[[65,80,100][setup_mode],[12,20,30][setup_mode]],17,BRASS)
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
	var e=LineEdit.new();e.placeholder_text="Random seed";e.custom_minimum_size.x=260;e.text=setup_seed;e.text_changed.connect(func(t):setup_seed=t);srow.add_child(e)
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
	var h=box(root,false);label(h,"TOUCH NATIONS",19,BRASS)
	label(h,"Round %d/%d · Target %d points"%[g.s.round,g.s.limit,g.s.target],16)
	var standings_btn=button(h,"Standings & Goal",func():go("standings"));standings_btn.size_flags_horizontal=Control.SIZE_SHRINK_END;standings_btn.custom_minimum_size.x=260
	var spacer=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;h.add_child(spacer)
	if g.p(g.actor()).ai>0:
		var skip=button(h,"Fast AI",func():settings.speed=3;Store.write_settings(settings);timer=99;move_until=0;move_animation={};animation_balances=[];dice_duration=40;rebuild());skip.size_flags_horizontal=Control.SIZE_SHRINK_END;skip.custom_minimum_size.x=100
	var pause_btn=button(h,"Pause",func():go("pause"));pause_btn.size_flags_horizontal=Control.SIZE_SHRINK_END;pause_btn.custom_minimum_size.x=100
	var warning_text=Explain.warning(g)
	var warning=label(root,warning_text,17,BRASS if warning_text.begins_with("WIN") or warning_text.begins_with("FINAL") or warning_text.begins_with("CLAIM") else MUTED)
	warning.clip_text=false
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
		label(q,"%d Credits · %d points%s"%[view.cash,view.lp," · CLAIM" if Explain.claim_ready(g,i) else " · AT RISK" if Explain.claim_pending(g,i) else ""],16)
	if handoff:
		label(root,"Pass the device to "+str(g.p(g.actor()).name),34,BRASS)
		button(root,"Ready",func():handoff=false;timer=0;rebuild());return
	if tutor:label(root,"Mira Vale · Tutorial %d/6  •  "%[tutorial_step+1]+PROMPTS[tutorial_step],16,BRASS)
	body=box(root,false);body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",8)
	var lp=panel(body);lp.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL;lp.get_parent().size_flags_stretch_ratio=1.65
	lp.add_theme_constant_override("separation",4)
	# The ring gets the whole left workspace rather than sharing a navigation row.
	circuit=Circuit.new();circuit.g=g;circuit.focus=selected;circuit.animation=move_animation;circuit.reduced=settings.motion;circuit.dice_start=dice_started;circuit.dice_duration=dice_duration;circuit.custom_minimum_size=Vector2(380,252);circuit.size_flags_horizontal=Control.SIZE_EXPAND_FILL;circuit.size_flags_vertical=Control.SIZE_EXPAND_FILL;lp.add_child(circuit);circuit.selected.connect(inspect_station)
	var you=own_seat();var q=animation_balances[you] if moving_visual() and animation_balances.size()>you else g.p(you)
	var tray=box(lp);tray.name="PersonalResourceTray";tray.add_theme_constant_override("separation",2)
	var tray_top=box(tray,false);tray_top.add_theme_constant_override("separation",8)
	var owner_label=label(tray_top,"YOU · "+str(q.name),17,Circuit.PC[int(q.color)]);owner_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;owner_label.clip_text=true
	label(tray_top,"◉ %d Credits   ★ %d Prestige"%[q.cash,q.p],17,BRASS)
	var tray_bottom=box(tray,false);tray_bottom.add_theme_constant_override("separation",8)
	for k in range(3):
		var rlabel=label(tray_bottom,"%s %s %d"%[["⚡","▣","◆"][k],Explain.RES[k],q.r[k]],17,BRASS)
		rlabel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var inc=g.income(you);label(lp,"Next Assembly: +%d Credits · +%d Energy · +%d Materials · +%d Knowledge"%[inc.c,inc.r[0],inc.r[1],inc.r[2]],15,MUTED)
	right=panel(body);right.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL;right.get_parent().size_flags_stretch_ratio=1.0
	right.add_theme_constant_override("separation",6)
	var nav1=box(right,false);nav1.add_theme_constant_override("separation",5)
	for t in ["Board","Nation","Market"]:button(nav1,t,func():open_tab(t),not inspecting and t==tab)
	var nav2=box(right,false);nav2.add_theme_constant_override("separation",5)
	var diplomacy_tab=button(nav2,"Diplomacy",func():open_tab("Diplomacy"),not inspecting and tab=="Diplomacy");diplomacy_tab.add_theme_font_size_override("font_size",mini(21,int(root.theme.default_font_size)))
	button(nav2,"Log",func():open_tab("Chronicle"),not inspecting and tab=="Chronicle")
	button(nav2,"Stations",func():go("stations"))
	label(right,str(g.p(g.actor()).name).to_upper()+" · "+("MOVING…" if moving_visual() else phase_name()),19,BRASS)
	if int(g.s.headline)>=0:button(right,Explain.headline_short(g),func():popup(Explain.headline(g)))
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
	return {"roll":"READY TO ROLL","move":"ROLLING DICE","buy":"PROJECT FOR SALE","auction":"WORLD AUCTION","debt":"DEBT RECOVERY","waiver":"LANDING FEE","assembly":"ASSEMBLY","card":"WORLD EVENT","choice":"CHOOSE YOUR REWARD","trade":"TRADE OFFER","manage":"DEVELOP YOUR NATION"}.get(g.s.phase,g.s.phase)
func station_card(v:Node,j:int):
	var b=g.board[j];var a=g.s.assets[j]
	label(v,"%02d · %s"%[j,b.name],25,CREAM)
	if b.kind in ["project","gateway"]:
		var owner="For sale" if a.owner<0 else str(g.p(int(a.owner)).name)
		label(v,("Trade port" if b.kind=="gateway" else Explain.GROUPS[int(b.group)])+" · Owner: "+owner,20,BRASS)
		label(v,"Purchase price: "+Explain.money(b.price))
		var current_fee=g.fee(j) if a.owner>=0 else (25 if b.kind=="gateway" else b.fee)
		if a.owner<0 and int(g.s.headline)==2:current_fee=int(current_fee*3/4)
		label(v,("Landing fee: " if a.owner>=0 else "Starting landing fee: ")+Explain.money(current_fee)+(" · FROZEN" if a.freeze>0 else ""))
		if b.kind=="gateway":
			label(v,"No upgrades. Visitors pay 25 Credits × the owner's operating trade ports (before world event discounts). Owner lands free.",18,MUTED)
		else:
			var l=g.level(j);var owner_id=int(a.owner) if a.owner>=0 else g.active()
			label(v,"Upgrade level %d / 3%s"%[l," · works as level %d"%g.effective(j) if l!=g.effective(j) and a.freeze==0 else ""],19,BRASS)
			label(v,"Produces %d %s when owner passes Assembly. Own landing gives 1 %s if operating."%[0 if a.freeze>0 else 1+g.effective(j),Explain.RES[int(b.resource)],Explain.RES[int(b.resource)]],18)
			if l<3:
				var c=g.up_cost(owner_id,j);var fee=int(b.fee)*g.MULT[l+1]
				if int(g.s.headline)==2:fee=int(fee*3/4)
				label(v,"Next upgrade costs "+Explain.cost(c,g.up_res(j)),19,BRASS)
				label(v,"At level %d: landing fee %s; %d %s per crossing; +1 upgrade point before other score changes."%[l+1,Explain.money(fee),l+2,Explain.RES[int(b.resource)]],17)
				if l==2:label(v,"Level 3 requires all 3 operating projects in this group.",17,MUTED)
				if a.owner>=0 and not g.up_allowed(owner_id,j):label(v,"Upgrade unavailable until the ownership, freeze or group balance requirement is met.",17,MUTED)
			else:label(v,"Fully upgraded. Level 3 works as level 2 if its group is incomplete.",17)
			label(v,"Own all 3 operating projects in one group: double level-0 fees, unlock level 3, and gain 3 score points. Upgrades within a complete group must stay balanced (within one level).",17,MUTED)
		if a.freeze>0:label(v,"Frozen: no fees, production or score. Reopen for %s."%Explain.money(int(a.freeze)+int(ceil(float(a.freeze)/5))),18,BRASS)
	else:
		label(v,"Public station · not for sale",18,BRASS)
		label(v,{"assembly":"Pass normally to collect 180 Credits, Energy, Materials and project production. Land here for one research purchase at a 50 Credit discount.","dispatch":"Draw a world event card. Its exact effect is shown before resolving.","breakthrough":"Draw an invention event card. Some offer choices.","market":"Trade 2 extra resource units during this turn.","tax":"Pay 70 Credits to the treasury.","grant":"Choose 100 Credits or 2 units of one resource.","inspection":"Choose to pay 50 Credits or spend 1 Knowledge (if available).","expo":"Choose 40 Credits or spend 60 Credits and 1 Knowledge to gain 4 Prestige."}.get(b.kind,""),19)

func actions(v:Node,types:Array=[],exclude:Array=[]):
	var serial=int(g.s.serial)
	for a in g.legal():
		if (types.is_empty() or a.t in types) and not a.t in exclude:
			var detail=Explain.detail(g,a)
			if not detail.is_empty():label(v,detail,17,MUTED)
			var b=button(v,Explain.action_text(g,a),func():commit(a,serial),g.p(g.actor()).ai>0 or moving_visual())
			b.tooltip_text=Explain.action_text(g,a)+"\n"+detail
func board_panel(v:Node):
	station_card(v,selected)
	if int(g.s.headline)>=0:label(v,Explain.headline(g),17,BRASS)
	label(v,"Public goals · each pays 80 Credits + 5 Prestige",20,BRASS)
	for j in range(mini(3,g.s.goals.size())):
		var id=int(g.s.goals[j]);label(v,str(g.goals[id])+" · "+Explain.GOALS[id],17,MUTED)
	if g.s.dice.size()==2:label(v,"Last dice  %d + %d"%g.s.dice,24,BRASS)
	label(v,"Market · %d resource units left to trade"%g.s.caps.market,16,MUTED)
	if not g.s.log.is_empty():label(v,"Latest: "+plain_log(str(g.s.log[-1])),16,MUTED)

func market_panel(v:Node):
	label(v,"RESOURCE MARKET",24,BRASS)
	label(v,"Buy: Energy or Materials 50 Credits; Knowledge 70. Sell: Energy or Materials 20; Knowledge 30.",17,MUTED)
	label(v,"%d resource units left to trade"%g.s.caps.market,20)
	if g.s.phase not in ["roll","manage"] or g.p(g.actor()).ai>0:
		label(v,"Available during your turn before rolling or during management. Resolve the current action first.",17,MUTED)
		button(v,"Back to turn",func():open_tab("Board"))
	else:
		actions(v,["market_buy","market_sell"])
		if g.s.phase=="manage":
			label(v,"Sell supplies (no market limit)",18,BRASS);actions(v,["sell"])
		button(v,"Back to board",func():open_tab("Board"))
func mandatory(v):
	var i=g.active()
	match g.s.phase:
		"move":
			label(v,"Watch the dice settle on the board.",23,BRASS);label(v,"The token will move one station at a time.",18);return
		"buy":
			var j=int(g.s.pending.station)
			label(v,g.board[j].name,25,BRASS)
			label(v,"For sale · %s. Buying adds 2 points before cash and group changes."%Explain.money(g.board[j].price),18)
			actions(v);station_card(v,j);return
		"auction":
			auction_panel(v);return
		"debt":
			label(v,"Amount owed: %d Credits"%g.s.pending.amount,28,BRASS);label(v,"To "+("Treasury" if g.s.pending.to<0 else str(g.p(int(g.s.pending.to)).name))+"  · Available %d Credits"%g.p(i).cash)
			label(v,"Sell supplies, remove upgrades or freeze projects. If still short, a financial reset forgives debt, returns projects to the market, resets cash to 350 Credits and removes up to 8 Prestige. Your country stays in the game.",18,MUTED)
		"waiver":label(v,"Landing fee: %d Credits to %s"%( [g.s.pending.fee,g.p(int(g.s.pending.to)).name]),26)
		"assembly":label(v,"Assembly research discount: 50 Credits",24,BRASS)
		"choice":
			station_card(v,int(g.p(i).pos))
		"card":
			var d=g.cards[g.s.pending.deck][int(g.s.pending.card)]
			label(v,d.name,29,BRASS);label(v,card_outcome(),20);actions(v);label(v,d.story,17,MUTED);return
		"trade":
			label(v,"Offer from "+str(g.p(i).name),24);label(v,"Receive: "+pack_text(g.s.pending.give));label(v,"Give: "+pack_text(g.s.pending.take))
	actions(v)
func auction_panel(v:Node):
	var a=g.s.pending;var bidder=g.actor();var cash=int(g.p(bidder).cash);var ai=g.p(bidder).ai>0
	var minimum=20 if int(a.bid)==0 else int(a.bid)+10
	var name=str(g.p(bidder).name)+" has" if ai else "You have"
	label(v,"%s %d Credits. Minimum bid: %d Credits."%[name,cash,minimum],22,BRASS if cash>=minimum else Color("#ffd3a2"))
	if cash<minimum:
		label(v,"Cannot bid · short %d Credits. Pass to continue."%(minimum-cash),19,Color("#ffd3a2"))
	label(v,"%s · Standing bid %d Credits"%[g.board[int(a.station)].name,a.bid],19)
	if a.leader>=0:label(v,"Leading: "+str(g.p(int(a.leader)).name),17,MUTED)
	var serial=int(g.s.serial);var allowed={}
	for q in g.legal():
		if q.t=="bid":allowed[int(q.v)]=q
	var amounts=[20] if int(a.bid)==0 else [minimum,int(a.bid)+20,int(a.bid)+50]
	for amount in amounts:
		var price=int(amount)
		var legal=allowed.has(price)
		var suffix=" · need %d more"%(price-cash) if cash<price else ""
		button(v,"Bid %d Credits%s"%[price,suffix],func():
			if allowed.has(price):commit(allowed[price],serial),not legal or ai or moving_visual())
	label(v,"Pass exits the auction. Last remaining bidder wins. %d eligible."%a.eligible.size(),16,MUTED)
	station_card(v,int(a.station))
func card_outcome():
	return Explain.event(g)

func nation(v:Node):
	var i=g.active();label(v,"Score · %d points"%g.score(i),25,BRASS)
	label(v,Explain.breakdown(g,i),17,MUTED)
	label(v,Explain.requirements(g,i),18)
	label(v,Explain.claim_text(g,i),18,BRASS)
	label(v,"Research · %d action remaining"%g.s.caps.research,21,BRASS)
	for k in range(3):
		var level=int(g.p(i).tech[k])
		label(v,"%s · level %d / 2"%[g.TECH[k],level],19)
		if level<2:label(v,"Next: "+Explain.cost(g.research_cost(i,k),[0,0,2+level])+" — "+Explain.research_benefit(k,level+1),17,MUTED)
	actions(v,["research"])
	label(v,"Projects · %d upgrades left"%g.s.caps.up,21,BRASS)
	for group in range(6):
		label(v,Explain.GROUPS[group]+" · %d / 3 operating"%g.group_count(i,group),20,Circuit.GC[group])
		for j in range(1,36,2):
			if int(g.board[j].group)==group and g.owned(i,j,false):label(v,"%s · Level %d · %d Credits fee%s"%[g.board[j].name,g.level(j),g.fee(j)," · frozen" if g.s.assets[j].freeze>0 else ""],17)
	actions(v,["upgrade","down","freeze","unfreeze"])

func diplomacy(v:Node):
	label(v,"Diplomatic projects",25,BRASS);label(v,"Earn Prestige (score points) through Aid Missions and Cultural Broadcasts, or buy a waiver for one future landing fee (up to 100 Credits).",18)
	if g.p(g.active()).waiver:label(v,"Fee waiver held",18,BRASS)
	actions(v,["dip"])
	if g.s.phase=="manage":button(v,"Compose trade",func():trade_to=(g.active()+1)%g.s.players.size();offer_give=g.pack();offer_take=g.pack();go("trade"),g.s.caps.trade<=0 or g.p(g.actor()).ai>0)
	else:label(v,"Trade and diplomatic actions unlock after landing.",18,MUTED)
func plain_log(t:String):
	var re=RegEx.new()
	var result=t
	for k in ["C","E","M","K","P"]:
		re.compile("([0-9])"+k+"\\b")
		result=re.sub(result,"$1 "+{"C":"Credits","E":"Energy","M":"Materials","K":"Knowledge","P":"Prestige"}[k],true)
	return result.replace("Acquired ","Bought ").replace("Civic Restructuring","Financial reset").replace("Leadership claim armed","Early-win claim started")
func chronicle(v):
	label(v,"GAME LOG · Seed "+str(g.s.seed),20,BRASS)
	for j in range(g.s.log.size()-1,maxi(-1,g.s.log.size()-201),-1):label(v,plain_log(str(g.s.log[j])),16)
func pack_text(b):return Explain.cost(b.c,b.r)+(" · "+", ".join(b.j.map(func(j):return g.board[int(j)].name)) if not b.j.is_empty() else "")
func number(parent,txt:String,start:int,maxval:int,step:int,cb:Callable):
	var row=box(parent,false);label(row,txt,17)
	var sp=SpinBox.new();sp.min_value=0;sp.max_value=maxval;sp.step=step;sp.value=start;sp.custom_minimum_size=Vector2(130,48);sp.value_changed.connect(cb);row.add_child(sp)
func trade_page():
	var i=g.active();label(root,"TRADE PROJECTS & RESOURCES",28,BRASS)
	var row=box(root,false);label(row,"Partner");var names=[];var ids=[]
	for k in range(g.s.players.size()):
		if k!=i:names.append(g.p(k).name);ids.append(k)
	option(row,names,ids.find(trade_to),func(k):trade_to=ids[k];offer_take=g.pack();rebuild())
	var h=box(root,false);h.size_flags_vertical=Control.SIZE_EXPAND_FILL
	for side in [0,1]:
		var own=i if side==0 else trade_to;var pack=offer_give if side==0 else offer_take
		var v=scroll(h);label(v,"YOU GIVE" if side==0 else "YOU RECEIVE",21,BRASS)
		number(v,"Credits",int(pack.c),int(g.p(own).cash),10,func(n):pack.c=int(n))
		for k in range(3):number(v,Explain.RES[k],int(pack.r[k]),int(g.p(own).r[k]),1,func(n):pack.r[k]=int(n))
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
		confirm("Give "+pack_text(offer_give)+"\nReceive "+pack_text(offer_take)+"\nScore: %d → %d; partner %d → %d. Projects keep upgrades and frozen status; group fees can change."%[pre[0],post[0],pre[1],post[1]],func():screen="game";commit(a,int(g.s.serial))))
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
func standings_page():
	label(root,"STANDINGS & HOW TO WIN",28,BRASS)
	label(root,Explain.warning(g),19,BRASS)
	var v=scroll(root)
	label(v,Explain.goal(g),19)
	var grid=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",10);grid.add_theme_constant_override("v_separation",10);v.add_child(grid)
	for i in g.rank_order():
		var q=g.p(i);var pane=panel(grid);pane.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label(pane,"%s · %d points"%[q.name,g.score(i)],22,Circuit.PC[int(q.color)])
		label(pane,Explain.requirements(g,i),18)
		label(pane,Explain.claim_text(g,i),17,BRASS)
		label(pane,Explain.breakdown(g,i),16,MUTED)
	label(v,"How your score is calculated",22,BRASS)
	label(v,"Prestige earned + 2 per operating project + 1 per effective upgrade + 3 per complete group + 2 per operating trade port + 2 per research level + 1 per 200 Credits saved (maximum 10). Frozen projects earn no points. Supplies do not score directly.",18,MUTED)
	label(v,"If scores tie: higher Prestige, then net asset value (cash + project prices + paid upgrades − freeze advances), then earlier starting seat. The standings are by score, not a guaranteed winner.",18,MUTED)
	button(root,"Back to board",func():go("game"))
func results_page():
	var w=int(g.s.winner)
	label(root,"THE WORLD’S SOLE SUPERPOWER · "+str(g.p(w).name),29,BRASS)
	var v=scroll(root)
	label(v,"Why the game ended",24,BRASS)
	label(v,"Round %d ended with a qualifying early-win claim held from the previous round."%g.s.round if g.s.early else "All %d rounds are complete. No earlier claim survived; the World Leadership Vote ranks everyone."%g.s.limit,20)
	label(v,"Why "+str(g.p(w).name)+" won",24,BRASS)
	label(v,Explain.reason(g),20)
	label(v,"%d points · %d Credits · %d Prestige"%[g.score(w),g.p(w).cash,g.p(w).p],23)
	label(v,Explain.breakdown(g,w),17,MUTED)
	if g.s.early:
		label(v,"Qualifying claims: "+", ".join(Explain.contenders(g).map(func(i):return g.p(i).name))+". Only these countries could win this round, even if another country scored more.",17,MUTED)
		label(v,"All-country standings BY POINTS (not the early-win order)",22,BRASS)
	else:label(v,"Final ranking · points, Prestige, net assets, starting seat",22,BRASS)
	for i in g.rank_order():
		var q=g.p(i);var section=panel(v)
		label(section,("%s%d. %s · %d points%s"%["Point rank " if g.s.early else "",g.rank_order().find(i)+1,q.name,g.score(i)," · WINNER" if i==w else ""]),23,Circuit.PC[int(q.color)])
		label(section,Explain.breakdown(g,i),17)
		label(section,"Prestige %d · Net assets %d Credits · Starting seat %d"%[q.p,g.net(i),i+1],17,MUTED)
		for m in q.milestones.slice(maxi(0,q.milestones.size()-3)):label(section,"• "+plain_log(str(m)),16,MUTED)
	var row=box(root,false);button(row,"Play Again",func():reset_setup();go("setup"));button(row,"Home",func():go("home"))

func popup(msg:String):
	var d=AcceptDialog.new();d.dialog_text=msg;d.title="World Assembly";add_child(d);d.popup_centered(Vector2i(680,300));d.confirmed.connect(d.queue_free);d.canceled.connect(d.queue_free)
func confirm(msg:String,fn:Callable):
	var d=ConfirmationDialog.new();d.dialog_text=msg;d.title="Confirm";add_child(d);d.confirmed.connect(func():d.queue_free();fn.call());d.canceled.connect(d.queue_free);d.popup_centered(Vector2i(650,300))
func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:save()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen=="game":go("pause")
		elif screen in ["trade","stations","standings"]:go("game")
		elif screen=="pause":go("game")
		elif screen in ["settings","rules"]:go(return_screen)
		elif screen!="home":go("home")
