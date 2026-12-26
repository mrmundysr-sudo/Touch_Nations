extends SceneTree
const G=preload("res://scripts/core/game.gd")
const X=preload("res://scripts/ui/explain.gd")
const Store=preload("res://scripts/core/store.gd")
var checks=0
var failures=0
func ck(ok,why):
	checks+=1
	if not ok:failures+=1;print("FAIL ",why)
func start(n=2):
	var g=G.new()
	var seats=[]
	for k in range(n):seats.append({"name":["United States","Canada","Japan","Brazil"][k],"color":k,"ai":0})
	g.start(seats,1,423);g.s.goals=[];return g
func setup_claim(round_no=9):
	var g=start()
	g.s.round=round_no
	g.p(0).p=60;g.p(0).cash=2000;g.p(0).tech=[2,0,0]
	for j in [1,3,5]:g.s.assets[j].owner=0
	g.p(0).claim=round_no-1
	g.p(1).p=80;g.p(1).cash=2000
	g.s.turn=1;g.management()
	return g
func finish(g):
	return g.dispatch(g.action("end","End Turn"))
func roundtrip(g):
	var h=G.new()
	ck(h.restore(JSON.parse_string(JSON.stringify(g.snapshot()))),"schema 1 roundtrip")
	return h
func same(g,why):
	var h=roundtrip(g)
	ck(finish(g) and finish(h) and g.snapshot()==h.snapshot(),why)
func card(g,deck,id,choice=0):
	g.s.phase="card";g.s.pending={"deck":deck,"card":id,"depth":0}
	var text=X.event(g)
	ck(not text.is_empty(),deck+" "+str(id)+" explanation")
	ck(g.dispatch(g.action("card","Continue",{"v":choice})),deck+" "+str(id)+" legal resolve")
	return text
func _initialize():
	var g=setup_claim();ck(g.score(0)==83 and g.score(1)==90,"claimant 83 versus nonclaimant 90")
	ck(X.warning(g).contains(g.p(0).name) and X.requirements(g,0).contains("83/80") and X.turns_left(g)==1,"exact warning with turn remaining")
	same(g,"finish deterministic after reload")
	ck(g.s.winner==0 and g.s.early and X.contenders(g)==[0],"lower points winner is sole surviving claimant")
	ck(X.reason(g).contains("Only") and X.reason(g).contains(g.p(0).name),"reason identifies claimant")
	var restored=roundtrip(g);ck(restored.s.winner==0 and X.reason(restored)==X.reason(g),"results reload reason")
	g=setup_claim(20);same(g,"claim precedence at final round");ck(g.s.winner==0 and g.s.early,"claim first at final cap")
	g=setup_claim(20);g.p(0).claim=0;same(g,"no claim after reload");ck(g.s.winner==1 and not g.s.early and X.reason(g).contains("90 vs 83"),"final vote highest points")
	g=setup_claim();g.s.assets[5].freeze=80
	ck(X.warning(g).contains("AT RISK") and not g.surviving_claim(0),"frozen group interrupts claim")
	finish(g);ck(g.s.phase!="results" and g.p(0).claim==0,"broken claim cleared")
	g=setup_claim();g.p(0).restructured=true;finish(g);ck(g.s.phase!="results","restructuring prevents early win")
	g=setup_claim();g.p(0).claim=0;finish(g);ck(g.s.phase!="results" and g.p(0).claim==9 and g.s.round==10,"first qualifying round arms only")
	# Both qualifying countries, scores and tiebreaks.
	for condition in ["score","prestige","assets","seat"]:
		g=setup_claim(20)
		for j in [7,9,11]:g.s.assets[j].owner=1
		g.p(1).tech=[2,0,0];g.p(1).claim=19
		g.p(1).p=60
		match condition:
			"score":g.p(1).p=61
			"prestige":g.p(1).p=61;g.p(1).cash=1800
			"assets":g.p(1).cash=2500
			"seat":g.p(0).cash=2210
		# Purchase prices: farm group 420, power group 570. Match net exactly for seat case.
		if condition=="seat":g.p(0).cash=2150
		same(g,"both claims "+condition+" deterministic")
		ck(g.s.winner==(0 if condition=="seat" else 1),"claim tiebreak "+condition)
		ck(X.reason(g).to_lower().contains({"score":"highest score","prestige":"prestige broke","assets":"net asset value","seat":"starting seat"}[condition]),"claim reason "+condition)
	# Final-round ties separately, with no claims.
	for condition in ["prestige","assets","seat"]:
		g=start();g.s.round=20;g.s.turn=1;g.management()
		g.p(0).p=20;g.p(1).p=20;g.p(0).cash=2000;g.p(1).cash=2000
		if condition=="prestige":g.p(1).p=21;g.p(1).cash=1800
		if condition=="assets":g.p(1).cash=2100
		finish(g)
		ck(not g.s.early and g.s.winner==(0 if condition=="seat" else 1),"vote tiebreak "+condition)
		ck(X.reason(g).to_lower().contains({"prestige":"prestige broke","assets":"net asset value","seat":"starting seat"}[condition]),"vote reason "+condition)
	# Exact effect assertions for all cards, both choice paths, conditional losses, all-country effects.
	var dispatch=["100 Credits","60 Credits","2 Materials","2 Energy","1 Knowledge","fee waiver","1 Materials","1 Energy","20 Credits","2 Prestige","2 extra","back 3"]
	var breakthrough=["3 Energy","3 Materials","2 Knowledge","100 Credits","60 Credits","1 Knowledge","3 Prestige","120 Credits","EVERY country","1 Energy","80 Credits","50 Credits"]
	for deck in ["dispatch","breakthrough"]:
		for id in range(12):
			g=start(4);g.p(0).pos=14;g.p(0).r=[4,4,4]
			var before=g.snapshot()
			var t=card(g,deck,id)
			ck(t.contains((dispatch if deck=="dispatch" else breakthrough)[id]),deck+" "+str(id)+" correct explanation")
			var q=g.p(0)
			var old=before.players[0]
			var dc=int(q.cash-old.cash);var dp=int(q.p-old.p)
			if deck=="dispatch":
				match id:
					0:ck(dc==100,"trade winds")
					1:ck(dc==-60,"repairs")
					2:ck(q.r[1]==6,"shipment")
					3:ck(q.r[0]==6,"forecast")
					4:ck(q.r[2]==5,"lecture")
					5:ck(q.waiver,"waiver")
					6:ck(q.r[1]==3 and dc==0,"materials loss")
					7:ck(q.r[0]==3 and dc==0,"energy loss")
					8:ck(dc==-60 and g.p(1).cash==1220 and g.p(2).cash==1220 and g.p(3).cash==1220,"20 per other nation")
					9:ck(dp==2,"founders")
					10:ck(dc==60 and g.s.caps.market==4,"market")
					11:ck(q.pos==11 and dc==0 and g.s.phase=="buy","detour resolves destination without income")
			else:
				match id:
					0:ck(q.r[0]==7,"battery")
					1:ck(q.r[1]==7,"materials")
					2:ck(q.r[2]==6,"scientists")
					3:ck(dc==100,"patent cash")
					4:ck(q.r[2]==5,"prototype free")
					5:ck(q.r[2]==3 and dc==0,"learning")
					6:ck(dp==3,"trust")
					7:ck(dc==120,"dividend")
					8:ck(q.r[2]==5 and g.p(1).r[2]==3 and g.p(2).r[2]==3 and g.p(3).r[2]==3 and dp==1,"open standards four nations")
					9:ck(q.r==[5,5,5],"horizons")
					10:ck(dc==80 and q.r[2]==5,"fellowship")
					11:ck(dc==50,"festival cash")
	for entry in [["dispatch",6,1,25],["dispatch",7,0,25],["breakthrough",5,2,30]]:
		g=start();g.p(0).r[entry[2]]=0
		var t=card(g,entry[0],entry[1]);ck(t.contains(str(entry[3])+" Credits instead") and g.p(0).cash==1200-entry[3],"conditional cash instead")
	g=start();g.p(0).waiver=true;ck(card(g,"dispatch",5).contains("30 Credits instead") and g.p(0).cash==1230,"duplicate waiver")
	for id in [3,4,11]:
		g=start();g.p(0).r=[4,4,4]
		card(g,"breakthrough",id,1)
		ck(g.p(0).p=={3:3,4:4,11:5}[id],"alternate choice "+str(id))
		if id==4:ck(g.p(0).cash==1140 and g.p(0).r[1]==3,"prototype actual cost")
		if id==11:ck(g.p(0).r==[3,4,3],"festival actual cost")
	g=start();card(g,"breakthrough",8);ck(g.p(0).r[2]==3 and g.p(1).r[2]==3 and g.p(0).p==1,"open standards two nations")
	# Headline data and discounts.
	g=start();g.s.assets[7].owner=0
	for h in range(6):
		g.s.headline=h;g.s.round=4;ck(X.headline(g).contains("All countries"),"headline "+str(h)+" scope")
	g.s.headline=0;ck(g.income(0).r[0]==3,"clean power bonus")
	g.s.headline=1;ck(g.up_cost(0,7)==80,"upgrade discount")
	g.s.headline=2;ck(g.fee(7)==19,"landing fee discount rounded down")
	g.s.headline=4;ck(g.research_cost(0,0,true)==70,"research discount stack")
	print("CLARITY ",checks," checks failures ",failures)
	quit(1 if failures else 0)
