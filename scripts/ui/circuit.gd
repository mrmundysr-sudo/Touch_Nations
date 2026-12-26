extends Control
signal selected(index:int)
const GC=[Color("#3f9b74"),Color("#e3ad35"),Color("#d4754e"),Color("#3b9fbe"),Color("#8771c6"),Color("#d56c9e")]
const PC=[Color("#f6b856"),Color("#59d6d4"),Color("#f08090"),Color("#a49afa")]
var g
var focus=0
var font=ThemeDB.fallback_font
var points=[]
var flag_cache={}
var owner_badges={}
var dice_start=0
var dice_duration=0
var token_bounds=[]
var tile_art={}
var tile_polygons=[]
var tile_rects:Array[Rect2]=[]
var scene_art={}
var globe_radius=0.0
var route_paths:Array[PackedVector2Array]=[]
var highlighted_edges=[]
var current_station=-1
var destination_station=-1
var origin_station=-1
var moving_seat=-1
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
	var gutter=12.0
	var row_gap=5.0
	var edge=29.0
	var middle=44.0
	var w=(size.x-2*edge-8*gutter)/9.0
	var h=(size.y-12-middle-3*row_gap)/4.0
	return Rect2(Vector2(edge+col*(w+gutter),6+row*(h+row_gap)+(middle if row>=2 else 0)),Vector2(w,h))
func project_tile(j:int,card:Rect2):
	var b=g.board[j];var own=int(g.s.assets[j].owner);var frozen=int(g.s.assets[j].freeze)>0
	var is_project=b.kind=="project"
	var group=GC[int(b.group)] if is_project else Color("#ad905f") if b.kind=="gateway" else Color("#73939b")
	var border=PC[int(g.p(own).color)%4] if own>=0 else Color("#8a8a77")
	var paper=Color("#f5ebd4") if not frozen else Color("#cedbd8")
	var body=card.grow(-4)
	var head=19.0
	var foot=24.0 if is_project else 20.0
	var image_box=Rect2(body.position+Vector2(0,head),Vector2(body.size.x,body.size.y-head-foot))
	draw_rect(Rect2(card.position+Vector2(1,3),card.size),Color("#081926aa"))
	rounded(card,paper,border,4 if own>=0 else 2,5)
	draw_rect(Rect2(body.position,Vector2(body.size.x,head)),group.darkened(.25))
	# The deed itself carries its owner's miniature flag, permanently.
	# Reserve separate header columns for station number, flag and upgrade pips.
	var number_size=11
	var number_width=font.get_string_size("%02d"%j,HORIZONTAL_ALIGNMENT_LEFT,-1,number_size).x
	draw_string(font,body.position+Vector2(2,13),"%02d"%j,HORIZONTAL_ALIGNMENT_LEFT,-1,number_size,Color("#fff5df"))
	var pip_width=6.0
	var pip_gap=7.5
	var pip_left=body.end.x-3-pip_width-2*pip_gap if is_project else body.end.x
	if is_project:
		var level=g.level(j)
		for k in range(3):
			var z=Vector2(pip_left+k*pip_gap,body.position.y+(head-pip_width)/2)
			var pip=Rect2(z,Vector2.ONE*pip_width)
			draw_rect(pip,Color("#ffe39a") if k<level else Color("#243c46"))
			draw_rect(pip,Color("#8e632d") if k<level else Color("#eee0bb88"),false,1)
	if own>=0 and b.kind in ["project","gateway"]:
		var country=str(g.p(own).name)
		var tex=flag_cache.get(country)
		var left=body.position.x+number_width+4
		var right=pip_left-2 if is_project else body.end.x-3
		var width=minf(28.0,right-left)
		var height=15.0
		var badge=Rect2(Vector2(left+(right-left-width)/2,body.position.y+(head-height)/2),Vector2(width,height))
		# At very narrow accessibility layouts, anchor the badge just below the
		# header instead of colliding with station numbers or upgrade markers.
		if width<15:
			badge=Rect2(Vector2(body.end.x-24,body.position.y+head+1),Vector2(23,14))
		owner_badges[j]={"owner":own,"country":country,"texture":tex,"rect":badge,"pip_left":pip_left,"number_right":left-2}
	if scene_art.has(j):
		# The illustration is the whole face of the deed, not an icon badge.
		draw_texture_rect(scene_art[j],image_box,false,Color(0.65,0.75,0.8,1) if frozen else Color.WHITE)
	else:
		draw_rect(image_box,Color("#ede3c8").lerp(group,.18))
		if tile_art.has(j):
			var side=minf(image_box.size.x,image_box.size.y)
			draw_texture_rect(tile_art[j],Rect2(image_box.get_center()-Vector2.ONE*side/2,Vector2.ONE*side),false)
	var text_col=Color("#243d46")
	var names=["Assembly", "Dawnseed Farm", "Dispatch", "Bluewater Fishery", "Market", "Verdant Greenhouse", "North Port", "Sunspire Solar", "Breakthrough", "Tidal Wind", "Contribution", "Aurora Power", "East Port", "Foundry Steelworks", "Dispatch", "Modular Factory", "Market", "Skyforge Plant", "South Port", "Meridian Freight", "Breakthrough", "Cloudbridge Airport", "Grant", "Horizon Rail", "West Port", "Lantern Lab", "Dispatch", "Helix Research", "Market", "Orbital Lab", "Inspection", "Prism Studios", "Breakthrough", "Worldstage Theater", "Global Expo", "Legacy Museum"]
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
func edge_path(j:int)->PackedVector2Array:
	var next=(j+1)%36
	var a:Vector2=points[j]
	var b:Vector2=points[next]
	if j in [8,17,26,35]:
		# Two distinct west-side lanes: near the cards 17→18, outside 35→0.
		var x=size.x-13 if j in [8,26] else (20.0 if j==17 else 8.0)
		return PackedVector2Array([a,Vector2(x,a.y),Vector2(x,b.y),b])
	return PackedVector2Array([a,b])
func route_point(path:PackedVector2Array,t:float)->Vector2:
	var total=0.0
	for i in range(path.size()-1):total+=path[i].distance_to(path[i+1])
	var distance=clampf(t,0,1)*total
	for i in range(path.size()-1):
		var len=path[i].distance_to(path[i+1])
		if distance<=len:return path[i].lerp(path[i+1],distance/maxf(len,.01))
		distance-=len
	return path[-1]
func draw_route_arrow(a:Vector2,b:Vector2,col:Color,backwards:bool=false):
	var d=(b-a).normalized()
	if backwards:d=-d
	var mid=(a+b)/2
	var tip=mid+d*4.5
	draw_colored_polygon(PackedVector2Array([tip,mid-d*3.5+d.orthogonal()*4.4,mid-d*3.5-d.orthogonal()*4.4]),col)
func move_progress()->Dictionary:
	var moving=not reduced and not animation.is_empty() and Time.get_ticks_msec()-int(animation.start)<int(animation.get("duration",950))
	var seat=int(animation.seat) if moving else g.active()
	var origin=int(animation.from) if moving else int(g.p(seat).pos)
	var steps=int(animation.steps) if moving else 0
	var rolling=g.s.phase=="move" and g.s.dice.size()==2
	# Don't leak the committed result while the physical dice are still rolling.
	var dice_settled=rolling and (reduced or Time.get_ticks_msec()-dice_start>=maxi(0,dice_duration-170))
	if not moving and dice_settled:steps=int(g.s.dice[0])+int(g.s.dice[1])
	var t=clampf(float(Time.get_ticks_msec()-int(animation.start))/maxf(1,float(animation.get("duration",950))),0,1) if moving else 0.0
	var travelled=float(abs(steps))*t
	var count=int(floor(travelled))
	return {"seat":seat,"origin":origin,"steps":steps,"moving":moving,"current":posmod(origin+int(signi(steps))*count,36),"destination":posmod(origin+steps,36) if steps!=0 else -1,"t":t}
func route_marks(info:Dictionary):
	origin_station=int(info.origin)
	current_station=int(info.current)
	destination_station=int(info.destination)
	moving_seat=int(info.seat)
	var steps=int(info.steps)
	var direction=signi(steps)
	highlighted_edges.clear()
	for n in range(abs(steps)):
		var a=posmod(origin_station+n*direction,36)
		highlighted_edges.append(a if direction>0 else posmod(a-1,36))
	var accent=PC[int(g.p(moving_seat).color)%4]
	# Metallic track under the cards. The arrowheads are drawn in each gap.
	for j in range(36):
		var planned=j in highlighted_edges
		var col=Color("#e9cf8f") if not planned else accent.lightened(.36)
		var path=route_paths[j]
		draw_polyline(path,Color("#0a1b28"),7 if planned else 5,true)
		draw_polyline(path,col,4.5 if planned else 2,true)
		if path.size()==4:
			draw_route_arrow(path[1],path[2],col,planned and direction<0)
			if j==35:
				# Repeated upward arrows prevent the long return from looking bidirectional.
				for f in [.22,.78]:
					var mid=path[1].lerp(path[2],f)
					var d=(path[2]-path[1]).normalized()*8
					draw_route_arrow(mid-d,mid+d,col,planned and direction<0)
		else:
			var a:Rect2=tile_rects[j]
			var b:Rect2=tile_rects[(j+1)%36]
			var forward=points[j].x<points[(j+1)%36].x
			var x1=a.end.x if forward else a.position.x
			var x2=b.position.x if forward else b.end.x
			draw_route_arrow(Vector2(x1,points[j].y),Vector2(x2,points[j].y),col,planned and direction<0)
func station_marker(j:int,tag:String,accent:Color,dest:bool=false,subtle:bool=false):
	var card:Rect2=tile_rects[j]
	# Outside halo leaves the deed's owner-colored border and upgrade marks intact.
	var rim=Color("#fff1b0") if dest else accent.lightened(.28)
	if subtle:rim=Color("#adc2cf")
	draw_rect(card.grow(2.5),Color("#0b2030"),false,5)
	draw_rect(card.grow(2.5),rim,false,2.4 if subtle else 3.2)
	var w=font.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x+9
	var badge=Rect2(card.position+Vector2(5,22),Vector2(w,15))
	rounded(badge,Color("#1a3444"),rim,1,3)
	centered_text(badge.get_center(),tag,10,rim)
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
	points.clear();tile_polygons.clear();tile_rects.clear();token_bounds.clear();owner_badges.clear()
	for j in range(36):
		var card=card_rect(j)
		tile_rects.append(card)
		points.append(card.get_center())
		tile_polygons.append(PackedVector2Array([card.position,Vector2(card.end.x,card.position.y),card.end,Vector2(card.position.x,card.end.y)]))
	route_paths.clear()
	for j in range(36):route_paths.append(edge_path(j))
	var info=move_progress()
	route_marks(info)
	for j in range(36):project_tile(j,tile_rects[j])
	var accent=PC[int(g.p(moving_seat).color)%4]
	if destination_station>=0 and origin_station!=current_station:station_marker(origin_station,"FROM",accent,false,true)
	station_marker(current_station,"HERE",accent)
	if destination_station>=0 and destination_station!=current_station:station_marker(destination_station,"LAND",accent,true)
	globe_radius=17.0
	var z=Vector2(55,c.y)
	small_globe(z,globe_radius)
	draw_string(font,z+Vector2(24,-3),"NEW DAWN",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#f6e2ae"))
	draw_string(font,z+Vector2(24,14),"WORLD CIRCUIT",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#aac1c7"))
	if destination_station>=0:
		var msg="%02d  →  %02d · %d steps"%[origin_station,destination_station,abs(int(info.steps))]
		fit_text(Vector2(size.x*.49,c.y),msg,16,size.x*.36,Color("#fff1b0"))
		dice_plate(Vector2(size.x*.81,c.y-5),65.0)
	elif g.s.phase=="move":
		dice_plate(Vector2(size.x*.60,c.y-5),65.0)
	else:
		var legend_x=size.x-31
		for i in range(5,-1,-1):
			var width=font.get_string_size(["Farms","Power","Factories","Transport","Research","Culture"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
			draw_rect(Rect2(legend_x-width-12,c.y-5,8,8),GC[i])
			draw_string(font,Vector2(legend_x-width,c.y+4),["Farms","Power","Factories","Transport","Research","Culture"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#c6d8d8"))
			legend_x-=width+21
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
		var tile=tile_rects[start]
		var here=route_point(route_paths[start],fposmod(loc,1.0))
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

		if i==moving_seat:draw_rect(rect.grow(3),Color("#fff1b0"),false,2.5)
		rounded(rect,color,Color("#fff8dc") if i==moving_seat else color.darkened(.4),2,4)
		var flag_rect=Rect2(rect.position+Vector2(3,3),Vector2(bw-6,13))
		if flag_cache.has(str(q.name)):draw_texture_rect(flag_cache[str(q.name)],flag_rect,false)
		var code={"United States":"US","United Kingdom":"UK","Australia":"AU","Brazil":"BR","Canada":"CA","France":"FR","Germany":"DE","India":"IN","Japan":"JP","Mexico":"MX","Nigeria":"NG","South Africa":"ZA"}.get(str(q.name),str(q.name).substr(0,2).to_upper())
		centered_text(rect.get_center()+Vector2(0,8),code+" "+str(i+1),10,Color("#142a3a"))
	# Draw the ownership badges last: moving/stacked country pawns can never
	# conceal the owner recorded on a concession.
	for j in owner_badges:
		var badge=owner_badges[j]
		var r:Rect2=badge.rect
		draw_rect(r.grow(1),Color("#132b3b"))
		if badge.texture!=null:
			draw_texture_rect(badge.texture,r,false)
		else:
			draw_rect(r,PC[int(g.p(badge.owner).color)%4])
			centered_text(r.get_center(),str(badge.country).substr(0,2).to_upper(),10,Color("#142a3a"))
		draw_rect(r,Color("#fff4dc"),false,1)
func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for hit in token_bounds:
			if hit.rect.has_point(e.position):
				focus=int(hit.station);selected.emit(focus);accept_event();return
		for j in range(tile_rects.size()):
			if tile_rects[j].grow(2).has_point(e.position):
				focus=j;selected.emit(j);accept_event();return
