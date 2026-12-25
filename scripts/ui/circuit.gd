extends Control
signal selected(index:int)
const GC=[Color("#3f9b74"),Color("#e3ad35"),Color("#d4754e"),Color("#3b9fbe"),Color("#8771c6"),Color("#d56c9e")]
const PC=[Color("#f6b856"),Color("#59d6d4"),Color("#f08090"),Color("#a49afa")]
var g
var focus=0
var font=ThemeDB.fallback_font
var points=[]
var flag_cache={}
var dice_start=0
var dice_duration=0
var token_bounds=[]
var tile_art={}
var tile_polygons=[]
var tile_rects:Array[Rect2]=[]
var scene_art={}
var globe_radius=0.0
var pulse=0.0
var animation={}
var reduced=false
func _ready():
	mouse_filter=Control.MOUSE_FILTER_STOP
	if g!=null:
		for j in range(36):
			var b=g.board[j]
			var id="%02d"%j if b.kind=="project" else str(b.kind)
			var file="res://assets/tiles/"+id+".svg"
			if ResourceLoader.exists(file):tile_art[j]=load(file)
			if b.kind=="project":
				var plate="res://assets/plates/%02d.svg"%j
				if ResourceLoader.exists(plate):scene_art[j]=load(plate)
		for q in g.s.players:
			var file="res://assets/flags/"+str(q.name).replace(" ","_")+".svg"
			if ResourceLoader.exists(file):flag_cache[str(q.name)]=load(file)
func _process(dt):
	pulse+=dt
	queue_redraw()
func draw_die(center:Vector2,face:int,d:float,tilt:float):
	var style=StyleBoxFlat.new()
	style.bg_color=Color("#f8eed8");style.set_corner_radius_all(int(d*0.14));style.border_color=Color("#cfac67");style.set_border_width_all(maxi(1,int(d*.035)));style.shadow_color=Color("#071827b0");style.shadow_size=int(d*.09);style.shadow_offset=Vector2(0,d*.08)
	draw_set_transform(center,tilt)
	draw_style_box(style,Rect2(Vector2(-d/2,-d/2),Vector2(d,d)))
	var positions={1:[Vector2(0,0)],2:[Vector2(-1,-1),Vector2(1,1)],3:[Vector2(-1,-1),Vector2(0,0),Vector2(1,1)],4:[Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)],5:[Vector2(-1,-1),Vector2(1,-1),Vector2(0,0),Vector2(-1,1),Vector2(1,1)],6:[Vector2(-1,-1),Vector2(1,-1),Vector2(-1,0),Vector2(1,0),Vector2(-1,1),Vector2(1,1)]}
	for pt in positions[clampi(face,1,6)]:draw_circle(pt*d*.255,d*.075,Color("#19364b"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
func dice_plate(center:Vector2,r:float):
	if g.s.dice.size()!=2:return
	var rolling=g.s.phase=="move"
	var moving=not animation.is_empty() and Time.get_ticks_msec()-int(animation.start)<int(animation.get("duration",950))
	if not rolling and not moving:return
	var d=r*.32
	var age=maxi(0,Time.get_ticks_msec()-dice_start)
	var animate=rolling and not reduced and age<maxi(0,dice_duration-170)
	var a=int(g.s.dice[0]);var b=int(g.s.dice[1]);var t=0.0;var bounce=0.0
	if animate:
		# Presentation-only arithmetic: never consumes the game's seeded RNG.
		a=1+posmod(int(age/75)*3+1,6);b=1+posmod(int(age/67)*5+3,6)
		t=sin(float(age)*.019)*.24;bounce=absf(sin(float(age)*.022))*d*.13
	draw_die(center+Vector2(-d*.65,-bounce),a,d,t)
	draw_die(center+Vector2(d*.65,-bounce*.65),b,d,-t)
	if not animate:
		var text="MOVE %d"%[int(g.s.dice[0])+int(g.s.dice[1])]
		var fs=int(d*.25)
		draw_string(font,center+Vector2(-font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x/2,d*.85),text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#fff0b5"))
func centered_text(z:Vector2,t:String,fs:int,col:Color):
	var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	draw_string(font,z+Vector2(-w/2,fs*.33),t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,col)
func fit_text(z:Vector2,t:String,fs:int,w:float,col:Color):
	while fs>9 and font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w:fs-=1
	centered_text(z,t,fs,col)
func rounded(rect:Rect2,col:Color,rim:Color,weight:int,radius:int=5):
	var sty=StyleBoxFlat.new()
	sty.bg_color=col;sty.border_color=rim;sty.set_border_width_all(weight);sty.set_corner_radius_all(radius)
	draw_style_box(sty,rect)
func card_rect(j:int)->Rect2:
	# A continuous folded circuit gives each concession a full rectangular deed.
	# The four rows snake left-to-right, right-to-left; the west return lane
	# connects station 35 back to the Assembly (0).
	var row=int(j/9)
	var col=j%9 if row%2==0 else 8-j%9
	var gutter=5.0
	var edge=22.0
	var middle=44.0
	var w=(size.x-2*edge-8*gutter)/9.0
	var h=(size.y-12-middle-3*gutter)/4.0
	return Rect2(Vector2(edge+col*(w+gutter),6+row*(h+gutter)+(middle if row>=2 else 0)),Vector2(w,h))
func project_tile(j:int,card:Rect2):
	var b=g.board[j];var own=int(g.s.assets[j].owner);var frozen=int(g.s.assets[j].freeze)>0
	var is_project=b.kind=="project"
	var group=GC[int(b.group)] if is_project else Color("#ad905f") if b.kind=="gateway" else Color("#73939b")
	var border=PC[int(g.p(own).color)%4] if own>=0 else Color("#8a8a77")
	var paper=Color("#f5ebd4") if not frozen else Color("#cedbd8")
	var body=card.grow(-4)
	var head=17.0
	var foot=24.0 if is_project else 20.0
	var image_box=Rect2(body.position+Vector2(0,head),Vector2(body.size.x,body.size.y-head-foot))
	draw_rect(Rect2(card.position+Vector2(1,3),card.size),Color("#081926aa"))
	rounded(card,paper,border,4 if own>=0 else 2,5)
	draw_rect(Rect2(body.position,Vector2(body.size.x,head)),group.darkened(.25))
	draw_string(font,body.position+Vector2(3,12),"%02d"%j,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#fff5df"))
	if is_project:
		var level=g.level(j)
		for k in range(3):
			var z=body.position+Vector2(body.size.x-7-(2-k)*9,head/2)
			draw_rect(Rect2(z-Vector2(3.3,3.3),Vector2(6.6,6.6)),Color("#ffe39a") if k<level else Color("#243c46"))
			draw_rect(Rect2(z-Vector2(3.3,3.3),Vector2(6.6,6.6)),Color("#8e632d") if k<level else Color("#eee0bb88"),false,1)
	elif own>=0:
		var badge=flag_cache.get(str(g.p(own).name))
		if badge!=null:draw_texture_rect(badge,Rect2(body.end.x-25,body.position.y+2,22,13),false)
	if scene_art.has(j):
		# The illustration is the whole face of the deed, not an icon badge.
		draw_texture_rect(scene_art[j],image_box,false,Color(0.65,0.75,0.8,1) if frozen else Color.WHITE)
	else:
		draw_rect(image_box,Color("#ede3c8").lerp(group,.18))
		if tile_art.has(j):
			var side=minf(image_box.size.x,image_box.size.y)
			draw_texture_rect(tile_art[j],Rect2(image_box.get_center()-Vector2.ONE*side/2,Vector2.ONE*side),false)
	var text_col=Color("#243d46")
	var names=["Assembly","Dawnseed Farms","Dispatch","Bluewater Fishery","Market","Verdant Greenhouse","N. Gateway","Sunspire Solar","Breakthrough","Tidal Wind","Contribution","Aurora Grid","E. Gateway","Foundry Works","Dispatch","Modular Works","Market","Skyforge Plant","S. Gateway","Meridian Freight","Breakthrough","Cloudbridge Air","Grant","Horizon Transit","W. Gateway","Lantern Lab","Dispatch","Helix Research","Market","Orbital Lab","Inspection","Prism Studios","Breakthrough","Worldstage","Global Expo","Legacy Pavilion"]
	var label_text:String=names[j]
	if is_project and label_text.contains(" "):
		var words=label_text.split(" ",false,1)
		fit_text(Vector2(body.get_center().x,body.end.y-17),words[0],12,body.size.x-2,text_col)
		fit_text(Vector2(body.get_center().x,body.end.y-5),words[1],11,body.size.x-2,text_col)
	else:fit_text(Vector2(body.get_center().x,body.end.y-9),label_text,12,body.size.x-2,text_col)
	if frozen:
		var zz=image_box.position+Vector2(12,12)
		draw_rect(Rect2(zz-Vector2(9,7),Vector2(18,18)),Color("#1e5268"))
		draw_arc(zz-Vector2(0,3),4,PI,TAU,12,Color("#e3edf0"),2,true)
		draw_rect(Rect2(zz-Vector2(5,3),Vector2(10,9)),Color("#e3edf0"))
	if j==focus:
		# Selection corners remain independent of the owner's full rim.
		for corner in [card.position+Vector2(1,1),Vector2(card.end.x-1,card.position.y+1),Vector2(card.position.x+1,card.end.y-1),card.end-Vector2.ONE]:
			var sx=1 if corner.x<card.get_center().x else -1
			var sy=1 if corner.y<card.get_center().y else -1
			draw_line(corner,corner+Vector2(sx*10,0),Color("#fff4ae"),3,true)
			draw_line(corner,corner+Vector2(0,sy*10),Color("#fff4ae"),3,true)
func arrow(a:Vector2,b:Vector2):
	var color=Color("#c2a56d")
	draw_line(a,b,color,1.5,true)
	var d=(b-a).normalized()
	draw_colored_polygon(PackedVector2Array([b,b-d*6+d.orthogonal()*3,b-d*6-d.orthogonal()*3]),color)
func small_globe(c:Vector2,r:float):
	draw_circle(c,r+2,Color("#ccb17a"),false,1.5,true)
	draw_circle(c,r,Color("#255469"))
	for k in [-0.5,0.0,.5]:
		var v=k*r;var x=sqrt(r*r-v*v)
		draw_line(c+Vector2(-x,v),c+Vector2(x,v),Color("#608997"),1,true)
	draw_arc(c,r*.52,-PI/2,PI/2,24,Color("#608997"),1,true)
	draw_colored_polygon(PackedVector2Array([c+Vector2(-.8,-.25)*r,c+Vector2(-.45,-.65)*r,c+Vector2(-.13,-.56)*r,c+Vector2(-.2,.14)*r,c+Vector2(-.5,.45)*r]),Color("#89ad91"))
	draw_colored_polygon(PackedVector2Array([c+Vector2(.1,-.8)*r,c+Vector2(.65,-.38)*r,c+Vector2(.35,.12)*r,c+Vector2(.7,.45)*r,c+Vector2(.2,.7)*r,c+Vector2(-.05,-.14)*r]),Color("#89ad91"))
func _draw():
	if g==null or g.s.is_empty() or size.x<300 or size.y<260:return
	var c=size/2
	points.clear();tile_polygons.clear();tile_rects.clear();token_bounds.clear()
	for j in range(36):
		var card=card_rect(j)
		tile_rects.append(card)
		points.append(card.get_center())
		tile_polygons.append(PackedVector2Array([card.position,Vector2(card.end.x,card.position.y),card.end,Vector2(card.position.x,card.end.y)]))
	# Brass return lane and arrows make the folded path unambiguous.
	var west=12.0
	draw_line(Vector2(west,points[35].y),Vector2(west,points[0].y),Color("#c2a56d"),2,true)
	arrow(Vector2(west,points[0].y),Vector2(21,points[0].y))
	arrow(Vector2(21,points[35].y),Vector2(west,points[35].y))
	for i in [8,17,26]:
		var x=size.x-12 if i!=17 else 12.0
		var a=Vector2(x,points[i].y)
		var b=Vector2(x,points[i+1].y)
		# Separate the middle-row turn from the west return lane.
		if i==17:a.x=19;b.x=19
		arrow(a,b)
	for j in range(36):project_tile(j,tile_rects[j])
	globe_radius=17.0
	var z=Vector2(55,c.y)
	small_globe(z,globe_radius)
	draw_string(font,z+Vector2(24,-3),"NEW DAWN",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#f6e2ae"))
	draw_string(font,z+Vector2(24,14),"WORLD CIRCUIT",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#aac1c7"))
	var legend_x=size.x-31
	for i in range(5,-1,-1):
		var width=font.get_string_size(g.GROUPS[i],HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
		draw_rect(Rect2(legend_x-width-12,c.y-5,8,8),GC[i])
		draw_string(font,Vector2(legend_x-width,c.y+4),g.GROUPS[i],HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#c6d8d8"))
		legend_x-=width+21
	if g.s.dice.size()==2 and (g.s.phase=="move" or (not animation.is_empty() and Time.get_ticks_msec()-int(animation.start)<int(animation.get("duration",950)))):
		draw_rect(Rect2(Vector2(size.x*.35,c.y-20),Vector2(size.x*.32,40)),Color("#173449"))
		dice_plate(Vector2(size.x*.51,c.y-5),65.0)
	# The country flags travel along the exact same station list and stay
	# upright. Slots reserve only the lower portion of an occupied card.
	for i in range(g.s.players.size()):
		var q=g.p(i);var loc=float(q.pos);var lift=0.0
		if not reduced and animation.get("seat",-1)==i:
			var t=clampf(float(Time.get_ticks_msec()-int(animation.start))/maxf(1,float(animation.get("duration",950))),0,1)
			var walk=float(abs(int(animation.steps)))*t
			var within=fmod(walk,1.0)
			loc=float(animation.from)+signf(float(animation.steps))*(floor(walk)+smoothstep(0,1,within))
			lift=sin(within*PI)*7 if t<1.0 else 0.0
		var start=posmod(int(floor(loc)),36)
		var next=(start+1)%36
		var tile=tile_rects[start]
		var here=points[start].lerp(points[next],fposmod(loc,1.0))
		# Travel along the return lane instead of jumping across the board.
		if start==35 and fposmod(loc,1.0)>0:
			var f=fposmod(loc,1.0)
			here=points[35].lerp(Vector2(12,points[35].y),f*4) if f<.25 else Vector2(12,lerpf(points[35].y,points[0].y,(f-.25)*2)) if f<.75 else Vector2(12,points[0].y).lerp(points[0],(f-.75)*4)
		var same=[]
		for k in range(g.s.players.size()):
			if g.p(k).pos==q.pos:same.append(k)
		var slot=same.find(i)
		var bw=minf(31.0,(tile.size.x-12)/2.0)
		var bh=26.0
		var row=int(slot/2)
		var col=slot%2
		var count=mini(2,same.size()-row*2)
		var chip=here+Vector2((col-(count-1)/2.0)*(bw+2),tile.size.y*.12-row*(bh+1)-lift)
		var rect=Rect2(chip-Vector2(bw,bh)/2,Vector2(bw,bh))
		var color=PC[int(q.color)%4]
		token_bounds.append({"seat":i,"station":int(q.pos),"rect":rect})
		draw_rect(Rect2(rect.position+Vector2(1,2),rect.size),Color("#071523ac"))
		rounded(rect,color,Color("#fff8dc") if i==g.actor() else color.darkened(.4),2,4)
		var flag_rect=Rect2(rect.position+Vector2(3,3),Vector2(bw-6,13))
		if flag_cache.has(str(q.name)):draw_texture_rect(flag_cache[str(q.name)],flag_rect,false)
		var code={"United States":"US","United Kingdom":"UK","Australia":"AU","Brazil":"BR","Canada":"CA","France":"FR","Germany":"DE","India":"IN","Japan":"JP","Mexico":"MX","Nigeria":"NG","South Africa":"ZA"}.get(str(q.name),str(q.name).substr(0,2).to_upper())
		centered_text(rect.get_center()+Vector2(0,8),code+" "+str(i+1),10,Color("#142a3a"))
func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for hit in token_bounds:
			if hit.rect.has_point(e.position):
				focus=int(hit.station);selected.emit(focus);accept_event();return
		for j in range(tile_rects.size()):
			if tile_rects[j].grow(2).has_point(e.position):
				focus=j;selected.emit(j);accept_event();return
