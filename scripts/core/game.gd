extends RefCounted
const RES=["E","M","K"]
const GROUPS=["Harvest","Energy","Industry","Logistics","Science","Culture"]
const TECH=["Economy","Science","Diplomacy"]
const BUY=[50,50,70]
const SELL=[20,20,30]
const MULT=[1,2,4,7]
var board=JSON.parse_string(FileAccess.get_file_as_string("res://data/board.json"))
var cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
var goals=JSON.parse_string(FileAccess.get_file_as_string("res://data/goals.json"))
var headlines=JSON.parse_string(FileAccess.get_file_as_string("res://data/headlines.json"))
var countries=JSON.parse_string(FileAccess.get_file_as_string("res://data/countries.json"))
var s={}
var rng=RandomNumberGenerator.new()
func shuffled(a:Array):
	var b=a.duplicate()
	for i in range(b.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var q=b[i];b[i]=b[j];b[j]=q
	return b
func start(seats:Array, mode:int, seed_value:int):
	rng.seed=seed_value
	var order=shuffled(seats)
	s={"schema":1,"seed":str(seed_value),"rng":"","players":[],"assets":[],"round":1,"limit":[12,20,30][mode],"target":[65,80,100][mode],"mode":mode,"turn":0,"phase":"roll","serial":0,"dice":[],"pending":{},"goals":shuffled(range(8)),"claimed":[],"headlines":shuffled(range(6)),"headline":-1,"deck":{"dispatch":shuffled(range(12)),"breakthrough":shuffled(range(12))},"discard":{"dispatch":[],"breakthrough":[]},"log":[],"winner":-1,"early":false}
	for i in range(36):s.assets.append({"owner":-1,"paid":[],"freeze":0})
	for seat in order:
		s.players.append({"name":seat.name,"color":seat.color,"ai":seat.ai,"cash":1200,"r":[3,3,2],"p":0,"tech":[0,0,0],"pos":0,"waiver":false,"claim":0,"restructured":false,"goals":[],"stats":{"turns":0,"buys":0,"upgrades":0,"research":0,"trade":0,"paid":0,"earned":0,"production":0,"reset":0,"prestige":0},"milestones":[]})
	start_turn()
	s.rng=str(rng.state)
func p(i:int):return s.players[i]
func active():return int(s.turn)
func actor():
	if s.phase=="auction":return int(s.pending.bidder)
	if s.phase=="trade":return int(s.pending.to)
	return active()
func logline(t:String, who:int=-1, milestone:bool=false):
	var name="Assembly" if who<0 else str(p(who).name)
	s.log.append("R%d · %s · %s"%[s.round,name,t])
	if milestone and who>=0:
		p(who).milestones.append(t)
		if p(who).milestones.size()>12:p(who).milestones.pop_front()
func start_turn():
	s.phase="roll";s.pending={};s.dice=[]
	s.caps={"market":2,"dir":[0,0,0],"up":2,"research":1,"trade":1,"dip":1}
	p(active()).stats.turns+=1
func owned(i:int, j:int, only_active:bool=true):
	return int(s.assets[j].owner)==i and (not only_active or int(s.assets[j].freeze)==0)
func group_count(i:int,g:int):
	var n=0
	for j in range(1,36,2):
		if int(board[j].group)==g and owned(i,j):n+=1
	return n
func gateways(i:int):
	var n=0
	for j in [6,12,18,24]:
		if owned(i,j):n+=1
	return n
func level(j:int):return s.assets[j].paid.size()
func effective(j:int):
	var a=s.assets[j]
	if int(a.owner)<0 or int(a.freeze)>0:return 0
	var l=level(j)
	if l==3 and group_count(int(a.owner),int(board[j].group))!=3:return 2
	return l
func fee(j:int):
	var a=s.assets[j];var b=board[j];var n=0
	if int(a.owner)<0 or int(a.freeze)>0:return 0
	if b.kind=="gateway":n=25*gateways(int(a.owner))
	elif b.kind=="project":
		n=int(b.fee)*MULT[effective(j)]
		if level(j)==0 and group_count(int(a.owner),int(b.group))==3:n*=2
	if int(s.headline)==2:n=int(n*3/4)
	return n
func breakdown(i:int):
	var b={"Prestige":int(p(i).p),"Projects":0,"Development":0,"Sectors":0,"Gateways":gateways(i)*2,"Research":0,"Treasury":mini(10,int(p(i).cash/200))}
	for j in range(1,36,2):
		if owned(i,j):b.Projects+=2;b.Development+=effective(j)
	for g in range(6):
		if group_count(i,g)==3:b.Sectors+=3
	for t in p(i).tech:b.Research+=int(t)*2
	return b
func score(i:int):
	var n=0
	for v in breakdown(i).values():n+=v
	return n
func net(i:int):
	var n=int(p(i).cash)
	for j in range(36):
		if owned(i,j,false):
			n+=int(board[j].price)-int(s.assets[j].freeze)
			for c in s.assets[j].paid:n+=int(c)
	return n
func eligible(i:int):
	return score(i)>=int(s.target) and (2 in p(i).tech) and has_group(i)
func surviving_claim(i:int):
	return eligible(i) and int(p(i).claim)==int(s.round)-1 and int(p(i).claim)>0 and not p(i).restructured
func has_group(i:int):
	for g in range(6):
		if group_count(i,g)==3:return true
	return false
func rank_order():
	var order=range(s.players.size())
	order.sort_custom(func(a,b):
		if score(a)!=score(b):return score(a)>score(b)
		if p(a).p!=p(b).p:return p(a).p>p(b).p
		if net(a)!=net(b):return net(a)>net(b)
		return a<b)
	return order
func credit(i:int,c:int):p(i).cash+=c
func res(i:int,r:int,n:int):
	var q=p(i);q.r[r]+=n
	if q.r[r]>15:
		var overflow=int(q.r[r])-15;q.r[r]=15;q.cash+=10*overflow;logline("Overflow sold %d%s for %dC"%[overflow,RES[r],overflow*10],i)
func prestige(i:int,n:int):
	p(i).p=maxi(0,int(p(i).p)+n)
	if n>0:p(i).stats.prestige+=n
func can_pay(i:int,c:int,r:Array=[0,0,0]):
	if p(i).cash<c:return false
	for k in range(3):
		if p(i).r[k]<r[k]:return false
	return true
func spend(i:int,c:int,r:Array=[0,0,0]):
	if not can_pay(i,c,r):return false
	credit(i,-c)
	for k in range(3):res(i,k,-int(r[k]))
	return true
func income(i:int):
	var q=p(i);var c=180+(40 if q.tech[0]>=1 else 0)+(60 if q.tech[0]>=2 else 0)
	var rr=[1,1,int(q.tech[1])]
	for j in range(1,36,2):
		if owned(i,j):
			rr[int(board[j].resource)]+=1+effective(j)
			if int(s.headline)==0 and int(board[j].group)==1:rr[0]+=1
	return {"c":c,"r":rr}
func crossing(i:int):
	var a=income(i);credit(i,a.c)
	for k in range(3):res(i,k,int(a.r[k]));p(i).stats.production+=int(a.r[k])
	logline("Assembly crossing +%dC, +%dE +%dM +%dK"%[a.c,a.r[0],a.r[1],a.r[2]],i)
func goal_ok(i:int,g:int):
	match g:
		0:return group_count(i,1)>=2
		1:return group_count(i,0)==3
		2,5,7:
			var n=0
			for j in range(1,36,2):
				if owned(i,j) and effective(j)>=(2 if g==7 else 1) and (g==7 or int(board[j].group)==(2 if g==2 else 5)):n+=1
			return n>=(3 if g==7 else 2)
		3:return gateways(i)>=2
		4:return 2 in p(i).tech
		6:
			var n=0
			for k in range(6):
				if group_count(i,k)>0:n+=1
			return n>=4
	return false
func settle_goals():
	for repeat in range(8):
		var did=false
		for idx in range(mini(3,s.goals.size())):
			var g=int(s.goals[idx])
			for i in range(s.players.size()):
				if goal_ok(i,g):
					s.goals.remove_at(idx);s.claimed.append(g);p(i).goals.append(g);credit(i,80);prestige(i,5);logline("Goal: "+str(goals[g])+" (+80C, +5P)",i,true);did=true;break
			if did:break
		if not did:break
func action(t:String,label:String,extra:Dictionary={}):
	var a={"t":t,"label":label};a.merge(extra);return a
func management():s.phase="manage";s.pending={}
func move():
	var i=active();var q=p(i);var d=int(s.dice[0])+int(s.dice[1])
	if s.dice[0]==s.dice[1]:res(i,2,1);logline("Doubles: +1K",i)
	var dest=int(q.pos)+d
	if dest>=36:crossing(i)
	q.pos=dest%36;logline("Moved %d → %s"%[d,board[int(q.pos)].name],i)
	landing(0)
func acquisition(i:int,j:int,c:int):
	if int(s.assets[j].owner)!=-1 or not spend(i,c):return false
	s.assets[j].owner=i;p(i).stats.buys+=1;logline("Acquired "+str(board[j].name)+" for %dC"%c,i,true);return true
func auction(j:int):
	var i=active();var q=range(s.players.size())
	s.phase="auction";s.pending={"station":j,"bidder":(i+1)%q.size(),"eligible":q,"leader":-1,"bid":0,"caps":{}}
	for k in q:s.pending.caps[str(k)]=ai_value(k,j)+(rng.randi_range(-int(board[j].price/10),int(board[j].price/10)) if p(k).ai==1 else 0)
	logline("Auction opened for "+str(board[j].name),i)
func auction_advance():
	var a=s.pending
	if a.eligible.is_empty() or (a.eligible.size()==1 and int(a.leader)==int(a.eligible[0])):
		if int(a.leader)>=0:acquisition(int(a.leader),int(a.station),int(a.bid))
		else:logline("Auction closed — no bids")
		management();return
	for offset in range(1,s.players.size()+1):
		var k=(int(a.bidder)+offset)%s.players.size()
		if k in a.eligible and k!=int(a.leader):a.bidder=k;return
func landing(depth:int):
	if depth>=8:logline("Circuit Safety Stop",active());management();return
	var i=active();var j=int(p(i).pos);var b=board[j];var a=s.assets[j]
	if b.kind in ["project","gateway"]:
		if int(a.owner)==-1:
			if p(i).cash>=b.price:s.phase="buy";s.pending={"station":j}
			else:auction(j)
		elif int(a.owner)==i:
			if b.kind=="project" and int(a.freeze)==0:res(i,int(b.resource),1);logline("Own project +1"+RES[int(b.resource)],i)
			management()
		elif fee(j)>0:
			if p(i).waiver:s.phase="waiver";s.pending={"station":j,"fee":fee(j),"to":int(a.owner)}
			else:debt(fee(j),int(a.owner),[])
		else:management()
		return
	match b.kind:
		"assembly":s.phase="assembly";s.pending={}
		"market":s.caps.market+=2;management()
		"dispatch","breakthrough":draw_card(str(b.kind),depth)
		"tax":debt(70,-1,[])
		"grant","expo","inspection":s.phase="choice";s.pending={"kind":b.kind}
		_:management()
func draw_card(deck:String,depth:int):
	if s.deck[deck].is_empty():
		s.deck[deck]=shuffled(s.discard[deck]);s.discard[deck]=[]
	var c=int(s.deck[deck].pop_front());s.discard[deck].append(c)
	s.phase="card";s.pending={"deck":deck,"card":c,"depth":depth}
func grant_waiver(i:int):
	if p(i).waiver:credit(i,30)
	else:p(i).waiver=true
func card_choices():
	if s.pending.deck=="breakthrough":
		match int(s.pending.card):
			3:return [action("card","Take 100C",{"v":0}),action("card","Gain 3 Prestige",{"v":1})]
			4:
				var a=[action("card","Gain 1K",{"v":0})]
				if can_pay(active(),60,[0,1,0]):a.append(action("card","Pay 60C + 1M → 4P",{"v":1}))
				return a
			11:
				var a=[action("card","Take 50C",{"v":0})]
				if can_pay(active(),0,[1,0,1]):a.append(action("card","1E + 1K → 5P",{"v":1}))
				return a
	return [action("card","Resolve card",{"v":0})]
func card_effect(v:int):
	var i=active();var d=str(s.pending.deck);var c=int(s.pending.card);var dep=int(s.pending.depth)
	logline(cards[d][c].name,i)
	management()
	if d=="dispatch":
		match c:
			0:credit(i,100)
			1:debt(60,-1,[])
			2:res(i,1,2)
			3:res(i,0,2)
			4:res(i,2,1)
			5:grant_waiver(i)
			6,7:
				var k=1 if c==6 else 0
				if p(i).r[k]>0:res(i,k,-1)
				else:debt(25,-1,[])
			8:
				var queue=[]
				for k in range(s.players.size()):
					if k!=i:queue.append(k)
				debt(20,int(queue.pop_front()),queue)
			9:prestige(i,2)
			10:credit(i,60);s.caps.market+=2
			11:p(i).pos=posmod(int(p(i).pos)-3,36);landing(dep+1)
	else:
		match c:
			0:res(i,0,3)
			1:res(i,1,3)
			2:res(i,2,2)
			3:
				if v==1:prestige(i,3)
				else:credit(i,100)
			4:
				if v==1:spend(i,60,[0,1,0]);prestige(i,4)
				else:res(i,2,1)
			5:
				if p(i).r[2]>0:res(i,2,-1)
				else:debt(30,-1,[])
			6:prestige(i,3)
			7:credit(i,120)
			8:
				for k in range(s.players.size()):res(k,2,1)
				prestige(i,1)
			9:
				for k in range(3):res(i,k,1)
			10:credit(i,80);res(i,2,1)
			11:
				if v==1:spend(i,0,[1,0,1]);prestige(i,5)
				else:credit(i,50)
func debt(c:int,to:int,queue:Array):
	s.phase="debt";s.pending={"amount":c,"to":to,"queue":queue}
	if p(active()).cash>=c:pay_debt()
func transfer_payment(c:int,to:int):
	credit(active(),-c);p(active()).stats.paid+=c
	if to>=0:credit(to,c);p(to).stats.earned+=c
	logline("Paid %dC to %s"%[c,"treasury" if to<0 else p(to).name],active())
func pay_debt():
	var a=s.pending.duplicate(true)
	if p(active()).cash<a.amount:return
	transfer_payment(int(a.amount),int(a.to))
	if a.queue.size()>0:debt(20,int(a.queue.pop_front()),a.queue)
	else:management()
func liquidate(t:String,j:int):
	var i=active();var a=s.assets[j] if j>=0 and j<36 else {}
	match t:
		"sell":
			res(i,j,-1);credit(i,SELL[j]);s.caps.dir[j]=-1;logline("Sold 1%s for %dC"%[RES[j],SELL[j]],i)
		"down":
			var c=int(a.paid.pop_back()/2);credit(i,c);logline("Downgraded "+str(board[j].name)+" +%dC"%c,i)
		"freeze":
			a.freeze=int(board[j].price/2);credit(i,int(a.freeze));logline("Frozen "+str(board[j].name)+" +%dC"%a.freeze,i)
		"unfreeze":
			var c=int(a.freeze)+int(ceil(float(a.freeze)/5));credit(i,-c);a.freeze=0;logline("Reopened "+str(board[j].name),i)
func auto_debt():
	var i=active()
	while s.phase=="debt":
		if p(i).cash>=s.pending.amount:pay_debt();continue
		var did=false
		for k in range(3):
			if p(i).r[k]>0 and s.caps.dir[k]!=1:liquidate("sell",k);did=true;break
		if did:continue
		var best=-1
		for j in range(1,36,2):
			if owned(i,j) and level(j)>0 and (best<0 or fee(j)<fee(best)):best=j
		if best>=0:liquidate("down",best);continue
		for j in range(36):
			if owned(i,j) and level(j)==0 and (best<0 or board[j].price<board[best].price):best=j
		if best>=0:liquidate("freeze",best);continue
		transfer_payment(int(p(i).cash),int(s.pending.to))
		for j in range(36):
			if owned(i,j,false):s.assets[j]={"owner":-1,"paid":[],"freeze":0}
		p(i).cash=350;p(i).r=[0,0,0];prestige(i,-8);p(i).waiver=false;p(i).claim=0;p(i).restructured=true;p(i).stats.reset+=1
		logline("Civic Restructuring: recovery charter, 350C; debt forgiven",i,true);management()
func up_cost(i:int,j:int):return maxi(0,int(board[j].up)-(20 if p(i).tech[0]==2 else 0)-(20 if int(s.headline)==1 else 0))
func up_res(j:int):return [[1,1,0],[2,2,0],[2,2,1]][level(j)]
func up_allowed(i:int,j:int):
	if board[j].kind!="project" or not owned(i,j) or level(j)>=3:return false
	var g=int(board[j].group)
	if level(j)==2 and group_count(i,g)!=3:return false
	if group_count(i,g)==3:
		var lo=4;var hi=0
		for k in range(1,36,2):
			if int(board[k].group)==g:
				var l=level(k)+(1 if k==j else 0);lo=mini(lo,l);hi=maxi(hi,l)
		if hi-lo>1:return false
	return true
func research_cost(i:int,k:int,assembly:bool=false):
	return maxi(0,([160,240][int(p(i).tech[k])])-(50 if assembly else 0)-(40 if int(s.headline)==4 else 0))
func dip_cost(i:int,k:int):return maxi(0,[90,80,60][k]-int(p(i).tech[2])*20)
func dip_res(k:int):return [[0,1,0],[0,0,1],[1,0,0]][k]
func liquid_actions(debt_mode:bool):
	var i=active();var a=[]
	for k in range(3):
		if p(i).r[k]>0 and s.caps.dir[k]!=1:a.append(action("sell","Sell 1%s +%dC"%[RES[k],SELL[k]],{"j":k}))
	for j in range(36):
		if not owned(i,j,false):continue
		if level(j)>0:a.append(action("down","Downgrade "+str(board[j].name)+" +%dC"%int(s.assets[j].paid[-1]/2),{"j":j}))
		elif owned(i,j):a.append(action("freeze","Freeze "+str(board[j].name)+" +%dC"%int(board[j].price/2),{"j":j}))
		elif not debt_mode and p(i).cash>=int(s.assets[j].freeze)+int(ceil(float(s.assets[j].freeze)/5)):a.append(action("unfreeze","Reopen "+str(board[j].name)+" −%dC"%(int(s.assets[j].freeze)+int(ceil(float(s.assets[j].freeze)/5))),{"j":j}))
	return a
func research_actions(assembly:bool):
	var i=active();var a=[]
	if s.caps.research<=0:return a
	for k in range(3):
		var l=int(p(i).tech[k])
		if l<2 and can_pay(i,research_cost(i,k,assembly),[0,0,2+l]):a.append(action("research","%s %s · %dC + %dK"%[TECH[k],["I","II"][l],research_cost(i,k,assembly),2+l],{"j":k}))
	return a
func market_actions():
	var i=active();var a=[]
	if s.caps.market<=0:return a
	for k in range(3):
		if s.caps.dir[k]!=-1 and p(i).r[k]<15 and p(i).cash>=BUY[k]:a.append(action("market_buy","Buy 1%s · %dC"%[RES[k],BUY[k]],{"j":k}))
		if s.caps.dir[k]!=1 and p(i).r[k]>0:a.append(action("market_sell","Sell 1%s · +%dC"%[RES[k],SELL[k]],{"j":k}))
	return a
func legal():
	var i=active();var a=[]
	match s.phase:
		"roll":a=[action("roll","Roll dice")]+market_actions()
		"move":a=[action("move","Move")]
		"buy":
			var j=int(s.pending.station)
			a=[action("buy","Acquire · %dC"%board[j].price),action("decline","Auction instead")]
		"auction":
			a=[action("pass","Pass")]
			var q=s.pending
			for v in ([20] if q.bid==0 else [int(q.bid)+10,int(q.bid)+20,int(q.bid)+50]):
				if p(actor()).cash>=v:a.append(action("bid","Bid %dC"%v,{"v":v}))
		"waiver":a=[action("waive","Use waiver (up to 100C)"),action("pay_fee","Pay full fee")]
		"debt":a=[action("auto","Auto Resolve")]+liquid_actions(true)
		"assembly":a=[action("skip","Continue to management")]+research_actions(true)
		"choice":
			match s.pending.kind:
				"grant":
					a=[action("choice","Gain 100C",{"v":0})]
					for k in range(3):a.append(action("choice","Gain 2"+RES[k],{"v":k+1}))
				"expo":
					a=[action("choice","Gain 40C",{"v":0})]
					if can_pay(i,60,[0,0,1]):a.append(action("choice","60C + 1K → 4P",{"v":1}))
				"inspection":
					a=[action("choice","Pay 50C",{"v":0})]
					if p(i).r[2]>0:a.append(action("choice","Spend 1K",{"v":1}))
		"card":a=card_choices()
		"trade":a=[action("accept","Accept trade"),action("reject","Reject")]
		"manage":
			a=[action("end","End Turn")]+market_actions()+research_actions(false)+liquid_actions(false)
			if s.caps.up>0:
				for j in range(1,36,2):
					if up_allowed(i,j) and can_pay(i,up_cost(i,j),up_res(j)):
						var r=up_res(j);a.append(action("upgrade","Upgrade %s · %dC + %dE %dM %dK"%[board[j].name,up_cost(i,j),r[0],r[1],r[2]],{"j":j}))
			if s.caps.dip>0:
				for k in range(3):
					if (k!=2 or not p(i).waiver) and can_pay(i,dip_cost(i,k),dip_res(k)):a.append(action("dip",["Aid Mission","Cultural Broadcast","Goodwill Corridor"][k]+" · %dC + 1%s"%[dip_cost(i,k),["M","K","E"][k]],{"j":k}))
	return a
func signature(a:Dictionary):
	return "%s:%d:%d"%[a.t,int(a.get("j",-1)),int(a.get("v",-1))]
func dispatch(a:Dictionary,serial:int=-1):
	if serial>=0 and serial!=int(s.serial):return false
	if a.t=="offer":
		if s.phase!="manage" or s.caps.trade<=0 or not valid_trade(a):return false
	else:
		var valid=false
		for b in legal():
			if signature(a)==signature(b):valid=true;break
		if not valid:return false
	var i=active();var who=actor();var j=int(a.get("j",-1));var v=int(a.get("v",0))
	var old_cash=[]
	var old_resources=[]
	var old_prestige=[]
	for q in s.players:old_cash.append(q.cash);old_resources.append(q.r.duplicate());old_prestige.append(q.p)
	match a.t:
		"roll":s.dice=[rng.randi_range(1,6),rng.randi_range(1,6)];s.phase="move";logline("Rolled %d + %d"%s.dice,i)
		"move":move()
		"buy":acquisition(i,int(s.pending.station),int(board[int(s.pending.station)].price));management()
		"decline":auction(int(s.pending.station))
		"bid":s.pending.bid=v;s.pending.leader=who;logline("Bid %dC"%v,who);auction_advance()
		"pass":s.pending.eligible.erase(who);auction_advance()
		"waive","pay_fee":
			var amount=int(s.pending.fee);var to=int(s.pending.to)
			if a.t=="waive":
				var w=mini(100,amount);p(i).waiver=false;credit(to,w);p(to).stats.earned+=w;amount-=w;logline("Waiver saved %dC"%w,i)
			debt(amount,to,[])
		"auto":auto_debt()
		"sell","down","freeze","unfreeze":
			liquidate(a.t,j)
			if s.phase=="debt" and p(i).cash>=s.pending.amount:pay_debt()
		"market_buy","market_sell":
			s.caps.market-=1
			if a.t=="market_buy":credit(i,-BUY[j]);res(i,j,1);s.caps.dir[j]=1
			else:liquidate("sell",j)
		"research":
			var assembly=s.phase=="assembly";var l=int(p(i).tech[j]);spend(i,research_cost(i,j,assembly),[0,0,2+l]);p(i).tech[j]+=1;s.caps.research-=1;p(i).stats.research+=1
			if j==1 and l==1:prestige(i,2)
			logline("Researched "+TECH[j]+" "+["I","II"][l],i,true)
			if assembly:management()
		"skip":management()
		"choice":
			var kind=s.pending.kind;management()
			match kind:
				"grant":
					if v==0:credit(i,100)
					else:res(i,v-1,2)
				"expo":
					if v==0:credit(i,40)
					else:spend(i,60,[0,0,1]);prestige(i,4)
				"inspection":
					if v==0:debt(50,-1,[])
					else:res(i,2,-1)
		"card":card_effect(v)
		"upgrade":
			var c=up_cost(i,j);spend(i,c,up_res(j));s.assets[j].paid.append(c);s.caps.up-=1;p(i).stats.upgrades+=1;logline("Developed "+str(board[j].name)+" to level %d"%level(j),i,true)
		"dip":
			spend(i,dip_cost(i,j),dip_res(j));s.caps.dip-=1
			match j:
				0:prestige(i,4 if p(i).tech[2]==2 else 3)
				1:prestige(i,4 if int(s.headline)==3 else 3)
				2:grant_waiver(i)
			logline(["Aid Mission","Cultural Broadcast","Goodwill Corridor"][j],i,true)
		"offer":s.caps.trade-=1;s.phase="trade";s.pending=a.duplicate(true)
		"accept","reject":
			if a.t=="accept" and valid_trade(s.pending):apply_trade(s.pending)
			else:logline("Trade rejected",i)
			management()
		"end":end_turn()
	settle_goals()
	var delta=[]
	for k in range(s.players.size()):
		var dc=int(p(k).cash)-int(old_cash[k])
		if dc!=0:delta.append("%s %s%dC"%[p(k).name,"+" if dc>0 else "",dc])
		var dp=int(p(k).p)-int(old_prestige[k])
		if dp!=0:delta.append("%s %s%dP"%[p(k).name,"+" if dp>0 else "",dp])
		for r in range(3):
			var dr=int(p(k).r[r])-int(old_resources[k][r])
			if dr!=0:delta.append("%s %s%d%s"%[p(k).name,"+" if dr>0 else "",dr,RES[r]])
	if not delta.is_empty():logline(" · ".join(delta))
	s.serial+=1;s.rng=str(rng.state)
	return true
func end_turn():
	if int(s.turn)+1<s.players.size():s.turn+=1;start_turn();return
	round_end()
func round_end():
	var winners=[]
	for i in rank_order():
		if surviving_claim(i):winners.append(i)
	if not winners.is_empty():s.winner=winners[0];s.early=true;s.phase="results";return
	if int(s.round)>=int(s.limit):s.winner=rank_order()[0];s.phase="results";return
	for i in range(s.players.size()):
		if eligible(i):
			if int(p(i).claim)==0:logline("Leadership claim armed",i,true)
			p(i).claim=int(s.round)
		else:p(i).claim=0
		p(i).restructured=false
	s.round+=1;s.turn=0
	if int(s.round)%4==0:
		if s.headlines.is_empty():s.headlines=shuffled(range(6))
		s.headline=int(s.headlines.pop_front())
		logline("Headline: "+str(headlines[int(s.headline)]))
		if int(s.headline)==5:
			for i in range(s.players.size()):credit(i,100)
	start_turn()
func pack(c:int=0,r:Array=[0,0,0],j:Array=[]):return {"c":c,"r":r.duplicate(),"j":j.duplicate()}
func valid_pack(i:int,b:Dictionary):
	if not b.has_all(["c","r","j"]) or b.r.size()!=3 or b.j.size()>3 or b.c<0 or (b.c>0 and b.c<10) or b.c!=int(b.c) or not can_pay(i,int(b.c),b.r):return false
	var seen=[]
	for n in b.r:
		if n<0 or n!=int(n):return false
	for j in b.j:
		if j!=int(j) or j<0 or j>=36 or int(j) in seen or not owned(i,int(j),false):return false
		seen.append(int(j))
	return b.c>=10 or b.r[0]+b.r[1]+b.r[2]>0 or b.j.size()>0
func valid_trade(a:Dictionary):
	if not a.has_all(["to","give","take"]):return false
	var to=int(a.to)
	return to>=0 and to<s.players.size() and to!=active() and valid_pack(active(),a.give) and valid_pack(to,a.take)
func apply_trade(a:Dictionary):
	var i=active();var to=int(a.to)
	# Simultaneous outgoing resources first, then incoming (caps after transfer).
	spend(i,int(a.give.c),a.give.r);spend(to,int(a.take.c),a.take.r)
	credit(i,int(a.take.c));credit(to,int(a.give.c))
	for k in range(3):res(i,k,int(a.take.r[k]));res(to,k,int(a.give.r[k]))
	for j in a.give.j:s.assets[int(j)].owner=to
	for j in a.take.j:s.assets[int(j)].owner=i
	p(i).stats.trade+=1;p(to).stats.trade+=1;logline("Trade completed with "+str(p(to).name),i,true)
func ai_value(i:int,j:int):
	var b=board[j];var val=int(b.price)+60*effective(j)
	if b.kind=="project":
		var n=group_count(i,int(b.group))
		val+=100 if n>=2 else (40 if n==1 else 0)
		val-=int(s.assets[j].freeze)+int(ceil(float(s.assets[j].freeze)/5))
	return val
func reserve(i:int):
	if p(i).ai==1:return 100
	if p(i).ai==2:return 180
	var n=180
	for j in range(36):
		if not owned(i,j,false):n=maxi(n,fee(j))
	return n
func pack_value(i:int,b:Dictionary,incoming:bool):
	var n=int(b.c)+int(b.r[0]+b.r[1])*30+int(b.r[2])*45
	for j in b.j:
		var k=int(j);var q=board[k];var value=int(q.price)+60*effective(k)-int(s.assets[k].freeze)-int(ceil(float(s.assets[k].freeze)/5))
		if q.kind=="project":
			var count=group_count(i,int(q.group))
			value+=100 if (count>=2 if incoming else count==3) else (40 if count==1 and incoming else 0)
		n+=value
	return n
func accepts(to:int,give:Dictionary,take:Dictionary):
	var factor=[1.0,0.85,1.0,1.1][int(p(to).ai)]
	if p(to).cash+give.c-take.c<reserve(to):return false
	if pack_value(to,give,true)<pack_value(to,take,false)*factor:return false
	var before=score(to);var saved=s.duplicate(true)
	apply_trade({"to":to,"give":give,"take":take});var loss=before-score(to);s=saved
	return loss<4
func ai_offer(i:int):
	if s.caps.trade<=0:return {}
	var best={};var gain=0;var tried=0
	for j in range(1,36,2):
		var owner=int(s.assets[j].owner)
		if owner<0 or owner==i or int(s.assets[j].freeze)>0 or group_count(i,int(board[j].group))<2:continue
		var price=int(board[j].price)+60*effective(j)
		var offers=[]
		for cash in [price,price+30,price+60,price+90]:
			offers.append(pack(cash))
			for k in range(3):
				if p(i).r[k]>=2:
					var rr=[0,0,0];rr[k]=2;offers.append(pack(maxi(0,cash-([60,60,90][k])),rr))
		for j2 in range(1,36,2):
			if not owned(i,j2) or int(board[j2].group)==int(board[j].group) or group_count(i,int(board[j2].group))==3:continue
			# Swap a complementary project; balance the price with a small cash difference.
			var v2=int(board[j2].price)+60*effective(j2)
			offers.append(pack(maxi(0,price-v2),[0,0,0],[j2]))
			offers.append(pack(maxi(0,price-v2+40),[0,0,0],[j2]))
		for give in offers:
			if tried>=40:return best
			tried+=1
			var a={"t":"offer","label":"Trade for "+str(board[j].name),"to":owner,"give":give,"take":pack(0,[0,0,0],[j])}
			if p(i).cash-int(give.c)<reserve(i) or not valid_trade(a):continue
			var v=pack_value(i,a.take,true)-pack_value(i,give,false)
			if v>gain and pack_value(owner,give,true)>=pack_value(owner,a.take,false) and (p(owner).ai==0 or accepts(owner,a.give,a.take)):gain=v;best=a
	return best
func hard_option(i:int,options:Array):
	# Evaluate immediate score and uniform expected access fees; compare feasible
	# pairs of upgrades plus research/diplomacy alternatives with reserved cash.
	var saved=s.duplicate(true);var base=score(i);var best={};var bv=0.0
	var remaining=maxi(1,int(s.limit)-int(s.round))
	for a in options:
		if not a.t in ["upgrade","research","dip"] or (a.t=="dip" and int(a.j)==2):continue
		if a.t=="research" and not (2 in p(i).tech):continue
		var reserve_before=reserve(i)
		if not dispatch(a):continue
		var safe=p(i).cash>=reserve_before or eligible(i)
		var immediate=score(i)-base
		var fees=0
		for j in range(36):
			if owned(i,j):fees+=fee(j)
		var val=float(immediate)+float(fees)*remaining/36.0/25.0
		if a.t=="upgrade" and safe and s.caps.up>0:
			var after_first=s.duplicate(true)
			for b in legal():
				if b.t!="upgrade":continue
				if dispatch(b):
					if p(i).cash>=reserve_before or eligible(i):
						var f2=0
						for j in range(36):
							if owned(i,j):f2+=fee(j)
						val=maxf(val,float(score(i)-base)+float(f2)*remaining/36.0/25.0)
				s=after_first.duplicate(true)
		s=saved.duplicate(true);rng.state=int(s.rng)
		if safe and val>bv:bv=val;best=a
	return best
func ai_action():
	var i=actor();var a=legal();var cash=int(p(i).cash);var r=reserve(i)
	if a.is_empty():return {}
	match s.phase:
		"buy":
			if cash-int(board[int(s.pending.station)].price)>=r:return a[0]
			return a[1]
		"auction":
			var j=int(s.pending.station);var cap=mini(cash-r,int(s.pending.caps[str(i)]))
			if p(i).ai==3:
				for k in range(s.players.size()):
					if k!=i and board[j].kind=="project" and group_count(k,int(board[j].group))==2:cap+=40;break
				cap=mini(cap,cash-r)
			for q in a:
				if q.t=="bid" and int(q.v)<=cap:return q
			return a[0]
		"waiver":return a[0] if s.pending.fee>=60 or cash<s.pending.fee else a[1]
		"trade":return a[0] if accepts(i,s.pending.give,s.pending.take) else a[1]
		"assembly":
			for q in a:
				if q.t=="research" and cash-research_cost(i,int(q.j),true)>=r:return q
			return a[0]
		"card","choice":
			if s.phase=="choice" and s.pending.kind=="inspection" and a.size()>1:return a[1] if cash<r+50 or p(i).r[2]>=4 else a[0]
			if s.phase=="choice" and s.pending.kind=="grant":
				if cash<r+100:return a[0]
				var need=0
				for k in range(3):
					if p(i).r[k]<p(i).r[need]:need=k
				return a[need+1]
			if a.size()>1 and (score(i)>=s.target-15 or s.round>=s.limit*0.75):return a[-1]
			return a[0]
		"manage":
			var order=[0,1,2] if s.round<=s.limit/2 else [1,0,2]
			if s.caps.research>0 and not (2 in p(i).tech):
				for k in order:
					if p(i).tech[k]>=2:continue
					var need=2+int(p(i).tech[k])
					if cash-research_cost(i,k)>=r:
						for q in a:
							if q.t=="research" and q.j==k:return q
						if p(i).r[2]<need and cash-research_cost(i,k)-(need-int(p(i).r[2]))*BUY[2]>=r and need-int(p(i).r[2])<=int(s.caps.market):
							for q in a:
								if q.t=="market_buy" and q.j==2:return q
			if p(i).ai==3:
				var hard=hard_option(i,a)
				if not hard.is_empty():return hard
			var best={};var value=-1.0
			for q in a:
				if q.t=="upgrade" and cash-up_cost(i,int(q.j))>=r:
					var k=int(q.j);var v=float(board[k].fee)*(MULT[level(k)+1]-MULT[level(k)])/maxi(1,up_cost(i,k))
					if v>value:value=v;best=q
					if p(i).ai==1:return q
			if not best.is_empty():return best
			# Plan a specific affordable upgrade and buy only its missing input.
			if s.caps.up>0 and s.caps.market>0:
				for j2 in range(1,36,2):
					if not up_allowed(i,j2):continue
					var rr=up_res(j2);var missing=0;var budget=up_cost(i,j2);var next=-1
					for k in range(3):
						var need=maxi(0,int(rr[k])-int(p(i).r[k]))
						if need>0:
							if s.caps.dir[k]==-1:need=99
							missing+=need;budget+=need*BUY[k];next=k
					if missing>0 and missing<=s.caps.market and cash-budget>=r:
						for q in a:
							if q.t=="market_buy" and q.j==next:return q
			for q in a:
				if q.t=="dip" and q.j!=2 and cash-dip_cost(i,int(q.j))>=r and (q.j!=1 or p(i).r[2]>3 or 2 in p(i).tech):return q
			var offer=ai_offer(i)
			if not offer.is_empty():return offer
			for q in a:
				if q.t=="research" and cash-research_cost(i,int(q.j))>=r+180:return q
			return a[0]
		_:return a[0]
	return a[0]
func snapshot():return s.duplicate(true)
func restore(d):
	if not d is Dictionary or d.get("schema",0)!=1 or not d.has_all(["seed","players","assets","rng","phase","turn","round","serial","caps","log","deck","discard","goals","claimed","headlines","headline","pending","dice","limit","target","winner","mode","early"]):return false
	if not d.players is Array or not d.assets is Array or not d.caps is Dictionary or not d.pending is Dictionary or not d.deck is Dictionary or not d.discard is Dictionary or not d.goals is Array or not d.log is Array or not str(d.rng).is_valid_int() or not str(d.seed).is_valid_int():return false
	if not d.caps.has_all(["market","dir","up","research","trade","dip"]) or not d.deck.has_all(["dispatch","breakthrough"]) or not d.discard.has_all(["dispatch","breakthrough"]):return false
	if d.round<1 or d.round>d.limit or not int(d.limit) in [12,20,30]:return false
	if d.players.size()<2 or d.players.size()>4 or d.assets.size()!=36 or int(d.turn)<0 or int(d.turn)>=d.players.size() or not d.phase in ["roll","move","buy","auction","waiver","debt","assembly","choice","card","trade","manage","results"]:return false
	for q in d.players:
		if not q is Dictionary or not q.has_all(["cash","r","tech","pos","p","name","color","ai","stats","milestones","claim","waiver","restructured","goals"]) or q.cash<0 or q.r.size()!=3 or q.tech.size()!=3 or q.pos<0 or q.pos>=36:return false
		for k in q.r:
			if k<0 or k>15:return false
	for q in d.assets:
		if not q is Dictionary or not q.has_all(["owner","paid","freeze"]) or q.owner< -1 or q.owner>=d.players.size() or q.paid.size()>3 or q.freeze<0:return false
	var required={"move":[],"buy":["station"],"auction":["station","bidder","eligible","leader","bid","caps"],"waiver":["station","fee","to"],"debt":["amount","to","queue"],"card":["deck","card","depth"],"choice":["kind"],"trade":["to","give","take"]}
	if required.has(d.phase) and not d.pending.has_all(required[d.phase]):return false
	if d.phase=="move" and (not d.dice is Array or d.dice.size()!=2 or d.dice[0]<1 or d.dice[0]>6 or d.dice[1]<1 or d.dice[1]>6):return false
	if d.phase=="auction" and (d.pending.bidder<0 or d.pending.bidder>=d.players.size() or d.pending.station<0 or d.pending.station>=36 or not d.pending.eligible is Array):return false
	if d.phase=="card" and (not str(d.pending.deck) in ["dispatch","breakthrough"] or d.pending.card<0 or d.pending.card>=12):return false
	if d.phase=="results" and (d.winner<0 or d.winner>=d.players.size()):return false
	s=integer_state(d);rng.seed=int(s.seed);rng.state=int(s.rng)
	return true

func integer_state(v):
	if v is float:return int(v)
	if v is Array:
		var a=[]
		for entry in v:a.append(integer_state(entry))
		return a
	if v is Dictionary:
		var d={}
		for k in v:d[k]=integer_state(v[k])
		return d
	return v
