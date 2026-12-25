extends Control
signal selected(index:int)
const GC=[Color("#3f9b74"),Color("#e3ad35"),Color("#d4754e"),Color("#3b9fbe"),Color("#8771c6"),Color("#d56c9e")]
const PC=[Color("#f6b856"),Color("#59d6d4"),Color("#f08090"),Color("#a49afa")]
var g
var focus=0
var font=ThemeDB.fallback_font
var points=[]
var token_pos=[]
var flag_cache={}
var dice_start=0
var dice_duration=0
var token_bounds=[]
var tile_art={}
var tile_polygons=[]
var track_center=Vector2.ZERO
var track_inner=0.0
var track_outer=0.0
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
		for q in g.s.players:
			var file="res://assets/flags/"+str(q.name).replace(" ","_")+".svg"
			if ResourceLoader.exists(file):flag_cache[str(q.name)]=load(file)
func _process(dt):
	pulse+=dt
	queue_redraw()
func glyph(pos:Vector2,group:int,col:Color,scale:float):
	var u=scale
	match group:
		0:
			draw_colored_polygon(PackedVector2Array([pos+Vector2(-10,8)*u,pos+Vector2(-4,-7)*u,pos+Vector2(9,-10)*u,pos+Vector2(5,4)*u]),col)
			draw_line(pos+Vector2(-8,10)*u,pos+Vector2(6,-5)*u,Color("#f5efcc"),2*u)
		1:draw_colored_polygon(PackedVector2Array([pos+Vector2(2,-13)*u,pos+Vector2(-9,1)*u,pos+Vector2(-1,1)*u,pos+Vector2(-4,13)*u,pos+Vector2(10,-3)*u,pos+Vector2(2,-3)*u]),col)
		2:
			draw_circle(pos,8*u,col)
			for a in range(8):draw_line(pos+Vector2.from_angle(a*TAU/8)*7*u,pos+Vector2.from_angle(a*TAU/8)*12*u,col,5*u)
			draw_circle(pos,3*u,Color("#172d41"))
		3:
			draw_line(pos+Vector2(-10,0)*u,pos+Vector2(7,0)*u,col,4*u)
			draw_colored_polygon(PackedVector2Array([pos+Vector2(3,-8)*u,pos+Vector2(12,0)*u,pos+Vector2(3,8)*u]),col)
		4:
			for a in range(3):
				var ps=PackedVector2Array()
				for k in range(25):
					var v=Vector2(cos(k*TAU/24)*12,sin(k*TAU/24)*5).rotated(a*PI/3)*u;ps.append(pos+v)
				draw_polyline(ps,col,1.8*u,true)
			draw_circle(pos,2.8*u,col)
		5:
			var ps=PackedVector2Array()
			for k in range(10):ps.append(pos+Vector2.from_angle(-PI/2+k*PI/5)*(12 if k%2==0 else 5.5)*u)
			draw_colored_polygon(ps,col)
		_:
			draw_circle(pos,9*u,col,false,2*u,true);draw_circle(pos,3*u,col)
func miniature(z:Vector2,gid:int,u:float):
	var col=GC[gid]
	draw_colored_polygon(PackedVector2Array([z+Vector2(-28,8)*u,z+Vector2(0,-6)*u,z+Vector2(28,8)*u,z+Vector2(0,22)*u]),Color("#27475b"))
	match gid:
		0:
			for k in range(4):
				draw_line(z+Vector2(-18+k*7,6)*u,z+Vector2(1+k*7,15)*u,col,4*u)
			glyph(z+Vector2(-6,-8)*u,0,col,u)
		1:
			for k in [-12,12]:
				var center=z+Vector2(k,-12)*u
				draw_line(center,z+Vector2(k,13)*u,Color("#d6e2dd"),2.5*u)
				for a in range(3):draw_line(center,center+Vector2.from_angle(a*TAU/3+k)*13*u,col,3*u)
		2:
			draw_rect(Rect2(z+Vector2(-16,-5)*u,Vector2(32,20)*u),col)
			draw_colored_polygon(PackedVector2Array([z+Vector2(-16,-5)*u,z+Vector2(-5,-15)*u,z+Vector2(5,-5)*u,z+Vector2(16,-14)*u,z+Vector2(16,-5)*u]),col.lightened(0.2))
			draw_rect(Rect2(z+Vector2(10,-22)*u,Vector2(5,20)*u),Color("#ece7d0"))
		3:
			draw_rect(Rect2(z+Vector2(-18,3)*u,Vector2(19,10)*u),col)
			draw_line(z+Vector2(12,8)*u,z+Vector2(12,-20)*u,Color("#f0d48e"),3*u)
			draw_line(z+Vector2(12,-20)*u,z+Vector2(-17,-20)*u,col,4*u)
			draw_line(z+Vector2(-13,-20)*u,z+Vector2(-13,-4)*u,col,2*u)
		4:
			draw_circle(z+Vector2(0,-1)*u,15*u,col)
			draw_rect(Rect2(z+Vector2(-15,1)*u,Vector2(30,12)*u),col)
			glyph(z+Vector2(0,-3)*u,4,Color("#dce5ef"),u*0.85)
		5:
			draw_rect(Rect2(z+Vector2(-21,-4)*u,Vector2(42,17)*u),col)
			draw_colored_polygon(PackedVector2Array([z+Vector2(-22,-4)*u,z+Vector2(0,-22)*u,z+Vector2(22,-4)*u]),col.lightened(.2))
			glyph(z+Vector2(0,-8)*u,5,Color("#fff0c4"),u*.7)
	draw_string(font,z+Vector2(-28,36)*u,g.GROUPS[gid],HORIZONTAL_ALIGNMENT_LEFT,-1,12*u,Color("#c7d9df"))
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
func arc_tile(c:Vector2,a:float,inner:float,outer:float,half:float):
	var poly=PackedVector2Array()
	for k in range(5):poly.append(c+Vector2.from_angle(a-half+2*half*k/4.0)*outer)
	for k in range(4,-1,-1):poly.append(c+Vector2.from_angle(a-half+2*half*k/4.0)*inner)
	return poly
func stroke_polygon(poly:PackedVector2Array,col:Color,width:float):
	var closed=poly.duplicate();closed.append(poly[0]);draw_polyline(closed,col,width,true)
func centered_text(z:Vector2,t:String,fs:int,col:Color):
	var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	draw_string(font,z+Vector2(-w/2,fs*.33),t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,col)
func project_tile(j:int,c:Vector2,r:float,scale:float):
	var a=-PI/2+j*TAU/36
	var dir=Vector2.from_angle(a)
	var b=g.board[j];var own=int(g.s.assets[j].owner);var frozen=int(g.s.assets[j].freeze)>0
	var is_project=b.kind=="project"
	var group=GC[int(b.group)] if is_project else Color("#c5aa70") if b.kind=="gateway" else Color("#7da0a8")
	var half=TAU/72-0.009
	var outer=r*1.092;var inner=r*.715
	var tile=arc_tile(c,a,inner,outer,half)
	tile_polygons.append(tile)
	points.append(c+dir*r)
	var border=PC[int(g.p(own).color)%4] if own>=0 else Color("#425b69")
	var paper=Color("#f5edd8").lerp(group,0.18 if is_project else 0.1)
	if frozen:paper=Color("#b9cbd0")
	draw_colored_polygon(tile,paper)
	# Sector-color enamel inlay, independent from the owner's clear border.
	draw_colored_polygon(arc_tile(c,a,outer-17*scale,outer,half-0.006),group.darkened(.22))
	if own>=0:
		stroke_polygon(tile,Color("#203843"),5.1*scale)
		stroke_polygon(tile,border,3.3*scale)
	else:stroke_polygon(tile,border,1.8*scale)
	var art_pos=c+dir*(r*.915)
	var side=40*scale
	if tile_art.has(j):
		draw_texture_rect(tile_art[j],Rect2(art_pos-Vector2(side,side)/2,Vector2(side,side)),false,Color(0.68,0.75,0.80,1) if frozen else Color.WHITE)
	else:glyph(art_pos,int(b.group),Color("#18364b"),scale)
	centered_text(c+dir*(outer-8.5*scale),"%02d"%j,maxi(10,int(13*scale)),Color("#fff4dd"))
	# Each lit brass pip is a development level; actual level 3 remains visible
	# even if it is dormant. Frozen deeds instead show a blue lock.
	if frozen:
		var z=c+dir*(inner+10*scale)
		var lock_color=Color("#2c5870")
		draw_arc(z+Vector2(0,-3)*scale,4.5*scale,PI,TAU,10,lock_color,2*scale,true)
		draw_rect(Rect2(z+Vector2(-6,-3)*scale,Vector2(12,9)*scale),lock_color)
		draw_circle(z+Vector2(0,1)*scale,1.3*scale,Color("#d4e6eb"))
	elif is_project and own>=0:
		var p0=c+dir*(inner+9*scale)
		for k in range(3):
			var z=p0+Vector2((k-1)*8.6*scale,0)
			draw_rect(Rect2(z-Vector2(3.1,3.1)*scale,Vector2(6.2,6.2)*scale),Color("#e2a73a") if k<g.level(j) else Color("#b7b5a5"))
			if k<g.level(j):draw_rect(Rect2(z-Vector2(3.1,3.1)*scale,Vector2(6.2,6.2)*scale),Color("#735427"),false,maxf(1,scale))
		if g.level(j)>g.effective(j):centered_text(c+dir*(inner+19*scale),"Ⅱ",maxi(8,int(9*scale)),Color("#704b23"))
	elif own>=0:
		# Gateways have no development levels: their owner's border is the claim.
		centered_text(c+dir*(inner+9*scale),"•",maxi(10,int(13*scale)),border.darkened(.25))
	# A small brass pointer selects the deed without replacing the owner rim.
	if j==focus:
		var z=c+dir*(outer+5*scale);var tangent=Vector2.from_angle(a+PI/2)
		draw_colored_polygon(PackedVector2Array([z+dir*6*scale,z-tangent*5*scale,z+tangent*5*scale]),Color("#fff0a8"))
func _draw():
	if g==null or g.s.is_empty():return
	var c=size/2
	var r=minf(size.x,size.y)*0.449
	var scale=r/242.0
	if scale<=0:return
	draw_circle(c,r*1.12,Color("#0c253b"))
	draw_circle(c,r*1.105,Color("#b09360"),false,2,true)
	# A charted fictional globe, hand-drawn polygons and parallel circles.
	var globe=r*0.685
	draw_circle(c,globe+6,Color("#d8af5e"),false,4,true)
	draw_circle(c,globe,Color("#174b66"))
	for k in range(-2,3):
		var y=float(k)*globe/3
		var x=sqrt(maxf(0,globe*globe-y*y))
		draw_line(c+Vector2(-x,y),c+Vector2(x,y),Color("#33728a"),1,true)
	for k in [-0.7,-0.35,0.0,0.35,0.7]:
		var pts=PackedVector2Array()
		for j in range(33):pts.append(c+Vector2(sin(j*PI/32)*globe*k,cos(j*PI/32)*globe))
		draw_polyline(pts,Color("#36778e"),1,true)
	var islands=[[[ -0.73,-0.29],[-0.55,-0.59],[-0.20,-0.62],[-0.11,-0.38],[-0.29,-0.26],[-0.18,0.01],[-0.41,0.14],[-0.51,-0.11]],[[0.12,-0.67],[0.45,-0.62],[0.65,-0.35],[0.46,-0.19],[0.7,0.03],[0.38,0.15],[0.07,-0.1],[-0.04,-0.4]],[[0.22,0.25],[0.55,0.22],[0.62,0.46],[0.23,0.64],[0.04,0.48]],[[-0.51,0.27],[-0.24,0.28],[-0.16,0.61],[-0.38,0.73],[-0.59,0.50]]]
	for island in islands:
		var poly=PackedVector2Array()
		for pt in island:poly.append(c+Vector2(pt[0],pt[1])*globe)
		draw_colored_polygon(poly,Color("#407d76"))
		draw_polyline(poly,Color("#80a99a"),1,true)
	var total=0
	for j in range(36):total+=g.effective(j)
	for k in range(mini(total,32)):
		var q=c+Vector2.from_angle(k*2.39996)*globe*(0.18+0.6*float(k%7)/7)
		draw_circle(q,2.6*scale,Color("#fce5a3"))
	draw_circle(c,globe*0.41,Color("#0f2a42"))
	draw_circle(c,globe*0.41,Color("#e5bd67"),false,2,true)
	draw_string(font,c+Vector2(-63, -9)*scale,"NEW DAWN",HORIZONTAL_ALIGNMENT_LEFT,-1,20*scale,Color("#fbe5ac"))
	draw_string(font,c+Vector2(-54, 16)*scale,"WORLD CIRCUIT",HORIZONTAL_ALIGNMENT_LEFT,-1,13*scale,Color("#c0d9e0"))
	if size.x>r*3.15:
		for gid in range(6):
			var x=c.x+(r+74*scale)*(1 if gid>=3 else -1)
			var y=c.y+((gid%3)-1)*r*0.58
			miniature(Vector2(x,y),gid,scale*1.25)
	points.clear();tile_polygons.clear()
	track_center=c;track_inner=r*.715;track_outer=r*1.092
	for j in range(36):project_tile(j,c,r,scale)
	# Large flag-topped embassy pawns inside the station ring. Separate groups
	# into two rows, so four players on Assembly remain readable.
	token_bounds.clear()
	for i in range(g.s.players.size()):
		var q=g.p(i);var loc=float(q.pos);var lift=0.0
		if not reduced and animation.get("seat",-1)==i:
			var t=clampf(float(Time.get_ticks_msec()-int(animation.start))/maxf(1,float(animation.get("duration",950))),0,1)
			var walk=float(abs(int(animation.steps)))*t
			var within=fmod(walk,1.0)
			var step_progress=floor(walk)+smoothstep(0.0,1.0,within)
			loc=float(animation.from)+signf(float(animation.steps))*step_progress
			lift=sin(within*PI)*8*scale if t<1.0 else 0.0
		var ang=-PI/2+loc*TAU/36
		var dir=Vector2.from_angle(ang)
		var same=[]
		for k in range(g.s.players.size()):
			if g.p(k).pos==q.pos:same.append(k)
		var slot=same.find(i)
		var per_row=mini(2,same.size())
		var row=int(slot/2)
		var column=slot%2
		var count_this_row=mini(2,same.size()-row*2)
		var off=(column-(count_this_row-1)/2.0)*39*scale
		var tangent=Vector2.from_angle(ang+PI/2)
		var z=c+dir*(r*.60-row*35*scale)+tangent*off-Vector2(0,lift)
		var chosen=false
		# A neighboring station can be closer than a flag's width. Test the
		# real upright rectangle and shift only its presentation, not its lie.
		var candidates=[z]
		for depth in [0,1,2]:
			for sideways in [0,-21,21,-39,39]:
				candidates.append(c+dir*(r*.60-depth*34*scale)+tangent*sideways*scale-Vector2(0,lift))
		for candidate in candidates:
			var bounds=Rect2(candidate-Vector2(18,18)*scale,Vector2(36,34)*scale).grow(1.5*scale)
			var clash=false
			for hit in token_bounds:
				if bounds.intersects(hit.rect.grow(1.5*scale)):clash=true;break
			if not clash and candidate.distance_to(c)<track_inner-15*scale:
				z=candidate;chosen=true;break
		var color=PC[int(q.color)%4]
		# Fine tether preserves the exact station connection for offset flags.
		draw_line(c+dir*(track_inner-2*scale),z,Color(color,0.78),1.7*scale,true)
		var rim=Color("#fff1c7") if i==g.actor() else color.darkened(.25)
		var rect=Rect2(z-Vector2(18,18)*scale,Vector2(36,34)*scale)
		token_bounds.append({"seat":i,"station":int(q.pos),"rect":rect})
		var shadow=Rect2(rect.position+Vector2(2,3)*scale,rect.size)
		draw_rect(shadow,Color("#071523b0"))
		var coin=StyleBoxFlat.new();coin.bg_color=color;coin.border_color=rim;coin.set_border_width_all(maxi(1,int(2*scale)));coin.set_corner_radius_all(int(5*scale))
		draw_style_box(coin,rect)
		var flag_rect=Rect2(rect.position+Vector2(4,4)*scale,Vector2(28,17)*scale)
		if flag_cache.has(str(q.name)):draw_texture_rect(flag_cache[str(q.name)],flag_rect,false)
		else:
			draw_rect(flag_rect,Color("#172b3b"));draw_string(font,flag_rect.position+Vector2(8,12)*scale,str(q.name).substr(0,2).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,int(10*scale),Color("#ffffff"))
		var code={"United States":"US","United Kingdom":"UK","Australia":"AU","Brazil":"BR","Canada":"CA","France":"FR","Germany":"DE","India":"IN","Japan":"JP","Mexico":"MX","Nigeria":"NG","South Africa":"ZA"}.get(str(q.name),str(q.name).substr(0,2).to_upper())
		draw_string(font,rect.position+Vector2(5,30)*scale,"%s %d"%[code,i+1],HORIZONTAL_ALIGNMENT_LEFT,-1,int(10*scale),Color("#0e2233"))
		if int(q.claim)>0:draw_rect(rect.grow(3*scale),Color(color,0.65 if reduced else 0.45+0.23*sin(pulse*4)),false,2*scale)
	dice_plate(c,r)
func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for hit in token_bounds:
			if hit.rect.has_point(e.position):
				focus=int(hit.station);selected.emit(focus);accept_event();return
		# The complete radial deed, including its outer and inner edges, is tappable.
		var delta=e.position-track_center
		if delta.length()>=track_inner-4 and delta.length()<=track_outer+8:
			var j=posmod(int(round((delta.angle()+PI/2)*36/TAU)),36)
			focus=j;selected.emit(j);accept_event()
