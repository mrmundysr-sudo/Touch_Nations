extends SceneTree
const G=preload("res://scripts/core/game.gd")
var n=0
var fail=0
func ck(v:bool,t:String):
	n+=1
	if not v:fail+=1;print("FAIL ",t)
func fresh():
	var g=G.new()
	g.start([{"name":"A","ai":2,"color":0},{"name":"B","ai":2,"color":1},{"name":"C","ai":2,"color":2}],1,33)
	return g
func own(g,i,j,levels:Array=[]):g.s.assets[j]={"owner":i,"paid":levels.duplicate(),"freeze":0}
func act(g,t,j=-1,v=0):
	for a in g.legal():
		if a.t==t and (j<0 or a.get("j",-1)==j) and (t not in ["bid","card","choice"] or a.v==v):return g.dispatch(a)
	return false
func reload(g):
	var h=G.new();ck(h.restore(JSON.parse_string(JSON.stringify(g.snapshot()))),"restore "+str(g.s.phase));return h
func same(g,h):return JSON.stringify(g.snapshot(), "", true)==JSON.stringify(h.snapshot(), "", true)
func _initialize():
	var g=fresh();var ids={}
	for b in g.board:ids[int(b.id)]=true
	ck(ids.size()==36,"board uniqueness");ck(g.board.filter(func(b):return b.kind=="project").size()==18,"projects");ck(g.board.filter(func(b):return b.kind=="gateway").size()==4,"gateways")
	for k in range(6):ck(g.board.filter(func(b):return int(b.group)==k).size()==3,"group %d"%k)
	g.p(0).pos=30;g.s.dice=[3,3];g.s.phase="move";var c=g.p(0).cash;var k=g.p(0).r[2];var h=reload(g)
	ck(act(g,"move") and act(h,"move") and same(g,h),"pending dice deterministic")
	ck(g.p(0).pos==0 and g.p(0).cash==c+180 and g.p(0).r[2]==k+1,"cross once doubles once");ck(not act(g,"move"),"duplicate prevented")
	g=fresh();own(g,0,1);own(g,0,3);own(g,0,5)
	ck(g.fee(1)==40,"complete base");g.s.assets[1].paid=[80];ck(g.fee(1)==40,"upgraded no double")
	g.s.assets[1].paid=[80,80,80];ck(g.fee(1)==140,"level 3");g.s.assets[3].freeze=70;ck(g.fee(1)==80 and g.fee(3)==0,"dormant, frozen")
	g.s.assets[3].freeze=0;ck(g.fee(1)==140,"reactive");g.s.headline=2;ck(g.fee(1)==105,"ports floor")
	g.s.headline=1;g.p(0).tech[0]=2;ck(g.up_cost(0,5)==40,"stacked construction")
	g.s.headline=4;ck(g.research_cost(0,1,true)==70,"stacked research")
	g.p(0).r[0]=14;c=g.p(0).cash;g.res(0,0,4);ck(g.p(0).r[0]==15 and g.p(0).cash==c+30,"overflow")
	g=fresh();g.auction(1);ck(act(g,"pass") and act(g,"pass") and act(g,"pass"),"all pass");ck(g.s.assets[1].owner==-1 and g.s.phase=="manage","all pass free")
	g.auction(1);ck(act(g,"pass") and act(g,"pass") and act(g,"bid",-1,20),"decliner bids");ck(g.s.assets[1].owner==0,"decliner wins")
	g.auction(3);ck(act(g,"bid",-1,20),"first bid");h=reload(g);ck(act(g,"pass") and act(h,"pass") and act(g,"pass") and act(h,"pass") and same(g,h),"auction resume identical")
	g=fresh();g.management();own(g,0,1,[80]);own(g,1,3);var a={"t":"offer","to":1,"give":g.pack(0,[0,0,0],[1]),"take":g.pack(30,[0,0,0],[3])}
	ck(g.dispatch(a),"valid offer");h=reload(g);ck(act(g,"accept") and act(h,"accept") and same(g,h),"trade resume");ck(g.s.assets[1].owner==1 and g.level(1)==1 and g.s.assets[3].owner==0,"trade retained actual levels")
	ck(not g.dispatch({"t":"offer","to":0,"give":g.pack(10),"take":g.pack(10)}),"no self trade")
	g=fresh();g.p(0).cash=0;g.p(0).r=[0,0,0];own(g,0,1,[80]);g.debt(90,1,[])
	h=reload(g);ck(act(g,"auto") and act(h,"auto") and same(g,h),"debt resume");ck(g.s.assets[1].freeze==60 and g.p(0).cash==10 and g.level(1)==0,"downgrade then freeze")
	g.p(0).cash=72;g.management();ck(act(g,"unfreeze",1) and g.p(0).cash==0 and g.s.assets[1].freeze==0,"redemption ceil")
	g=fresh();g.p(0).cash=0;g.p(0).r=[0,0,0];g.p(0).p=6;g.p(0).claim=1;g.p(0).waiver=true;g.debt(60,1,[2]);ck(act(g,"auto"),"restructure");ck(g.p(0).cash==350 and g.p(0).p==0 and g.p(0).claim==0 and not g.p(0).waiver and g.p(0).stats.reset==1 and g.p(2).cash==1200,"forgive rest, one reset")
	g=fresh();g.s.goals=[0,3,4,1];own(g,0,7);own(g,0,9);own(g,0,1);own(g,0,3);own(g,0,5);own(g,1,7);own(g,1,11);g.settle_goals();ck(0 in g.p(0).goals or 0 in g.p(1).goals or not 0 in g.s.claimed,"valid goals")
	g=fresh();g.s.goals=[4,0];g.p(0).tech[0]=2;g.p(1).tech[0]=2;g.settle_goals();ck(4 in g.p(0).goals and not 4 in g.p(1).goals,"goal fixed seat tie");var p=g.p(0).p;g.settle_goals();ck(g.p(0).p==p,"goal once")
	g=fresh();g.s.goals=[];g.p(0).p=100;g.p(0).tech[0]=2;own(g,0,1);own(g,0,3);own(g,0,5);g.round_end();ck(g.p(0).claim==1 and g.s.winner==-1,"claim armed");h=reload(g);g.round_end();h.round_end();ck(g.s.winner==0 and g.s.early and same(g,h),"early claim resume")
	g=fresh();g.s.round=g.s.limit;g.p(2).p=1;g.round_end();ck(g.s.winner==2 and not g.s.early,"final fallback")
	for deck in ["dispatch","breakthrough"]:
		for j in range(12):
			g=fresh();g.s.phase="card";g.s.pending={"deck":deck,"card":j,"depth":0};g.p(0).pos=5
			h=reload(g);var aa=g.legal()
			ck(not aa.is_empty() and g.dispatch(aa[0]) and h.dispatch(aa[0]) and same(g,h),"card "+deck+str(j))
	g=fresh();g.s.deck.dispatch=[];g.s.discard.dispatch=range(12);g.draw_card("dispatch",0);ck(g.s.deck.dispatch.size()==11 and g.s.discard.dispatch.size()==1,"reshuffle")
	g=fresh();g.s.phase="card";g.s.pending={"deck":"dispatch","card":11,"depth":0};g.p(0).pos=5;g.s.deck.dispatch=[0];c=g.p(0).cash;act(g,"card",-1,0);ck(g.p(0).pos==2 and g.s.phase=="card","backward recursive");act(g,"card",-1,0);ck(g.p(0).cash==c+100,"backward no crossing")
	g=fresh();g.s.goals=[];g.management();g.p(0).tech[2]=2;g.p(0).r=[3,3,3];c=g.p(0).cash
	ck(g.dip_cost(0,0)==50 and act(g,"dip",0) and g.p(0).cash==c-50 and g.p(0).p==4,"Diplomacy II aid discount and prestige")
	g=fresh();g.s.goals=[];g.management();g.s.headline=3;g.p(0).tech[2]=2
	ck(act(g,"dip",1) and g.p(0).p==4,"Cultural Renaissance")
	g=fresh();g.s.goals=[];own(g,1,31,[180,180,180]);own(g,1,33,[180,180]);own(g,1,35,[180,180]);g.p(0).waiver=true;g.p(0).pos=31;c=g.p(0).cash;var other=g.p(1).cash;g.landing(0);var f=g.fee(31)
	ck(act(g,"waive") and not g.p(0).waiver and g.p(0).cash==c-(f-100) and g.p(1).cash==other+f,"partial waiver owner compensated")
	g=fresh();g.s.goals=[];own(g,0,6);own(g,0,12);ck(g.fee(6)==50,"gateway fee");g.s.assets[12].freeze=90;ck(g.fee(6)==25 and g.fee(12)==0,"gateway freeze")
	g=fresh();g.s.goals=[];ck(act(g,"market_buy",0),"market buy");ck(not act(g,"market_sell",0),"market arbitrage blocked");ck(act(g,"market_buy",1) and not act(g,"market_buy",2),"market cap");g.p(0).pos=4;g.landing(0);ck(act(g,"market_buy",2),"market bonus")
	g=fresh();g.s.goals=[4,0,3,1];g.p(0).tech[0]=2;own(g,0,1);own(g,0,3);own(g,0,5);g.settle_goals();ck(4 in g.p(0).goals and 1 in g.p(0).goals and g.p(0).p==10,"goal replacement currently satisfied")
	g=fresh();g.s.goals=[];g.s.round=g.s.limit;g.p(1).p=1;g.p(1).cash=1000;g.p(0).cash=1200;g.p(2).cash=0;g.round_end();ck(g.s.winner==1,"score tie prestige")
	g=fresh();g.s.goals=[];g.s.round=g.s.limit;g.p(1).cash=1250;g.round_end();ck(g.s.winner==1,"score prestige tie net")
	g=fresh();g.s.goals=[];g.s.round=g.s.limit;g.round_end();ck(g.s.winner==0,"complete tie seat order")
	g=fresh();g.s.goals=[];g.p(0).p=100;g.p(0).tech[0]=2;own(g,0,1);own(g,0,3);own(g,0,5);g.round_end();g.p(0).restructured=true;g.round_end();ck(g.s.winner==-1 and g.p(0).claim==2,"restructure prevents early win")
	g=fresh();g.s.goals=[];g.p(0).cash=0;g.auction(1);act(g,"pass");act(g,"pass");ck(not act(g,"bid",-1,20),"insufficient auction cash")
	g=fresh();g.management();ck(not g.dispatch({"t":"offer","to":0,"give":g.pack(10),"take":g.pack(10)}),"self trade independently blocked");var before=g.snapshot();ck(not g.dispatch({"t":"offer","to":1,"give":g.pack(99999),"take":g.pack(10)}) and same(g,reload(g)),"invalid transfer atomic")
	g=fresh();var valid=g.snapshot();var broken=valid.duplicate(true);broken.erase("rng");ck(not g.restore(broken) and JSON.stringify(g.snapshot())==JSON.stringify(valid),"invalid schema leaves state")
	print("RULES ",n," failures ",fail)
	quit(1 if fail else 0)
