extends Control
signal selected(index:int)
const GC=[Color("#3f9b74"),Color("#e3ad35"),Color("#d4754e"),Color("#3b9fbe"),Color("#8771c6"),Color("#d56c9e")]
const PC=[Color("#f6b856"),Color("#59d6d4"),Color("#f08090"),Color("#a49afa")]
var g
var focus=0
var font=ThemeDB.fallback_font
var points=[]
var token_pos=[]
var pulse=0.0
var animation={}
var reduced=false
func _ready():mouse_filter=Control.MOUSE_FILTER_STOP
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
func _draw():
	if g==null or g.s.is_empty():return
	var c=size/2
	var r=minf(size.x,size.y)*0.422
	var scale=r/242.0
	if scale<=0:return
	draw_circle(c,r*1.15,Color("#0c253b"))
	draw_circle(c,r*1.11,Color("#28465a"),false,1.5,true)
	# A charted fictional globe, hand-drawn polygons and parallel circles.
	var globe=r*0.77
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
	if size.x>r*2.8:
		for gid in range(6):
			var x=c.x+(r+51*scale)*(1 if gid>=3 else -1)
			var y=c.y+((gid%3)-1)*r*0.58
			miniature(Vector2(x,y),gid,scale*1.25)
	points.clear()
	var w=37*scale
	for j in range(36):
		var a=-PI/2+j*TAU/36
		var z=c+Vector2.from_angle(a)*r;points.append(z)
		var b=g.board[j];var own=int(g.s.assets[j].owner)
		var col=GC[int(b.group)] if b.kind=="project" else Color("#d5c093") if b.kind=="gateway" else Color("#41647e")
		draw_circle(z,w*0.53,Color("#0b1e31"))
		draw_circle(z,w*0.47,col)
		if j==focus:draw_circle(z,w*0.54,Color("#fff0b5"),false,3*scale,true)
		if b.kind=="project":glyph(z,int(b.group),Color("#102638"),scale*0.77)
		else:
			var sym={"assembly":"A","gateway":"G","dispatch":"D","breakthrough":"B","market":"M","tax":"C","grant":"+","inspection":"I","expo":"X"}.get(b.kind,"?")
			draw_string(font,z+Vector2(-5,5)*scale,sym,HORIZONTAL_ALIGNMENT_LEFT,-1,14*scale,Color("#102638") if b.kind=="gateway" else Color("#f4e8ce"))
		if own>=0:
			draw_circle(z+Vector2(w*0.34,-w*0.34),7*scale,PC[int(g.p(own).color)%4])
			if int(g.s.assets[j].freeze)>0:draw_line(z-Vector2(w/3,w/3),z+Vector2(w/3,w/3),Color("#e6e9ed"),3*scale)
			else:
				for k in range(g.level(j)):draw_rect(Rect2(z+Vector2((-10+8*k)*scale,12*scale),Vector2(5,4)*scale),Color("#ffefbf"))
	# Embassy beacons inset from the station, spaced by seat to avoid obscuring tiles.
	for i in range(g.s.players.size()):
		var q=g.p(i);var loc=float(q.pos)
		if not reduced and animation.get("seat",-1)==i:
			var t=clampf(float(Time.get_ticks_msec()-int(animation.start))/850.0,0,1)
			loc=float(animation.from)+float(animation.steps)*t
		var a=-PI/2+loc*TAU/36
		var same=[]
		for k in range(g.s.players.size()):
			if g.p(k).pos==q.pos:same.append(k)
		var z=c+Vector2.from_angle(a)*r*0.85+Vector2.from_angle(a+PI/2)*(same.find(i)-(same.size()-1)/2.0)*17*scale
		var color=PC[int(q.color)%4]
		if int(q.claim)>0:draw_circle(z,13*scale,Color(color,0.6 if reduced else 0.45+0.23*sin(pulse*4)),false,3*scale,true)
		draw_colored_polygon(PackedVector2Array([z+Vector2(-8,8)*scale,z+Vector2(8,8)*scale,z+Vector2(5,-6)*scale,z+Vector2(0,-12)*scale,z+Vector2(-5,-6)*scale]),color)
		draw_string(font,z+Vector2(-4,4)*scale,str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,12*scale,Color("#102638"))
func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var best=-1;var dist=100000.0
		for j in range(points.size()):
			var d=e.position.distance_to(points[j])
			if d<dist:dist=d;best=j
		if best>=0 and dist<maxf(28,size.y*0.065):focus=best;selected.emit(best);accept_event()
