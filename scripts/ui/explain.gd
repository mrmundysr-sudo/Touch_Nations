extends RefCounted
# Read-only presentation. The rule engine is the source of all balances,
# eligibility, discounts and ranking. No simulation or RNG during rendering.
const RES=["Energy","Materials","Knowledge"]
const GROUPS=["Farms","Power","Factories","Transport","Research","Culture"]
const SCORE_NAMES={"Prestige":"Prestige","Projects":"Projects","Development":"Upgrades","Sectors":"Complete groups","Gateways":"Trade ports","Research":"Research","Treasury":"Cash bonus"}
const GOALS=["Own 2 operating power projects","Own all 3 operating farms","Own 2 factories at level 1 or higher","Own 2 operating trade ports","Complete level 2 in any research path","Own 2 cultural projects at level 1 or higher","Own projects in 4 different groups","Own 3 projects at level 2 or higher"]
static func money(n):return "%d Credits"%int(n)
static func resources(r:Array):
	var units=[]
	for k in range(3):
		if int(r[k])>0:units.append("%d %s"%[r[k],RES[k]])
	return " + ".join(units)
static func cost(c,r:Array):
	var items=resources(r)
	return money(c)+(" + "+items if not items.is_empty() else "")
static func goal(g):
	return "Win early: reach %d points, own all 3 active projects in one group, and finish level 2 research. Keep all three at the next round end without financial restructuring. Otherwise the highest score wins after round %d."%[g.s.target,g.s.limit]
static func claim_ready(g,i):
	return g.surviving_claim(i)
static func claim_pending(g,i):
	return int(g.p(i).claim)>0 and int(g.p(i).claim)==int(g.s.round)-1
static func turns_left(g):
	return g.s.players.size()-int(g.s.turn)
static func warning(g):
	var names=[];var broken=[]
	for i in range(g.s.players.size()):
		if claim_pending(g,i):
			if claim_ready(g,i):names.append(g.p(i).name)
			else:broken.append(g.p(i).name)
	var turns="%d turn%s left this round"%[turns_left(g),"" if turns_left(g)==1 else "s"]
	if not names.is_empty():return "WIN POSSIBLE THIS ROUND: "+", ".join(names)+" · "+turns
	if not broken.is_empty():return "CLAIM AT RISK: "+", ".join(broken)+" · "+turns
	var remaining=int(g.s.limit)-int(g.s.round)
	if remaining==0:return "FINAL ROUND · "+turns+" · highest score wins unless a claim survives"
	var starting=[]
	for i in range(g.s.players.size()):
		if g.eligible(i):starting.append(g.p(i).name)
	if not starting.is_empty():return "CLAIM MAY START: "+", ".join(starting)+" · hold until next round ends"
	if remaining<=2:return "%d round%s after this one · final vote approaching"%[remaining,"" if remaining==1 else "s"]
	return "Round %d of %d · %d more after this one"%[g.s.round,g.s.limit,remaining]
static func claim_text(g,i):
	var q=g.p(i)
	if claim_pending(g,i):
		return "Can win at this round's end if requirements hold." if claim_ready(g,i) else "Claim at risk: restore missing requirements before round end."
	if g.eligible(i):
		return "All requirements met. Claim starts at round end; win only after the next round holds."
	if q.restructured:return "Financial reset canceled the old claim. Build a new claim."
	return "%d points short of target; check the missing group/research requirements."%maxi(0,int(g.s.target)-g.score(i)) if g.score(i)<g.s.target else "Points reached; complete the missing group or research requirement."
static func requirements(g,i):
	var best=0;var group=0
	for k in range(6):
		var n=g.group_count(i,k)
		if n>best:best=n;group=k
	var research=0
	for t in g.p(i).tech:research=maxi(research,int(t))
	return "%s Points: %d/%d\n%s Full group: %s %d/3 active\n%s Research level: %d/2"%["✓" if g.score(i)>=g.s.target else "○",g.score(i),g.s.target,"✓" if best==3 else "○",GROUPS[group],best,"✓" if research==2 else "○",research]
static func breakdown(g,i):
	var b=g.breakdown(i);var parts=[]
	for k in b:parts.append("%s +%d"%[SCORE_NAMES[k],b[k]])
	return "Points from: "+"  ·  ".join(parts)
static func contenders(g):
	if not g.s.early:return g.rank_order()
	return g.rank_order().filter(func(i):return claim_ready(g,i))
static func reason(g):
	var w=int(g.s.winner);var candidates=contenders(g)
	if candidates.size()<=1:
		return "Only "+str(g.p(w).name)+" kept a qualifying claim through the round-end check." if g.s.early else str(g.p(w).name)+" had the highest score."
	var runner=int(candidates[1])
	if g.score(w)!=g.score(runner):return "%s had the highest score among %s: %d vs %d."%[g.p(w).name,"surviving claimants" if g.s.early else "all countries",g.score(w),g.score(runner)]
	if g.p(w).p!=g.p(runner).p:return "Score tied at %d. Higher Prestige broke the tie: %d vs %d."%[g.score(w),g.p(w).p,g.p(runner).p]
	if g.net(w)!=g.net(runner):return "Score and Prestige tied. Higher net asset value broke the tie: %d vs %d Credits."%[g.net(w),g.net(runner)]
	return "Score, Prestige and net asset value tied. Earlier starting seat broke the tie: seat %d vs seat %d."%[w+1,runner+1]
static func headline_short(g):
	var k=int(g.s.headline)
	if k<0:return ""
	return ["Power: +1 Energy per crossing project","Upgrades: −20 Credits","All landing fees: −25%","Broadcast: +1 Prestige","Research: −40 Credits","Everyone received 100 Credits"][k]
static func headline(g):
	var k=int(g.s.headline)
	if k<0:return ""
	var effects=["All countries: each active power project produces 1 extra Energy when passing the Assembly.","All countries: each upgrade costs 20 fewer Credits (stacks with Economy level 2).","All countries: landing fees are 25% lower, rounded down.","All countries: Cultural Broadcast earns 1 extra Prestige.","All countries: research costs 40 fewer Credits (stacks with Assembly discount).","All countries received 100 Credits at the start of this round cycle. No ongoing effect."]
	return "%s — %s%s"%[g.headlines[k],effects[k],"" if k==5 else " Through round %d."%mini(int(g.s.limit),int(g.s.round/4)*4+3)]
static func event(g):
	var c=int(g.s.pending.card);var i=g.active();var q=g.p(i)
	if g.s.pending.deck=="dispatch":
		match c:
			0:return "Your country gains 100 Credits from new trade routes."
			1:return "Your country pays 60 Credits to the treasury for repairs."
			2:return "Your country gains 2 Materials."
			3:return "Your country gains 2 Energy."
			4:return "Your country gains 1 Knowledge."
			5:return "You already hold a fee waiver, so gain 30 Credits instead." if q.waiver else "Your country receives a fee waiver: use it once on a future landing fee to save up to 100 Credits. It lasts until used or a financial reset."
			6,7:
				var k=1 if c==6 else 0
				return "Your country loses 1 %s because you have it. No choice."%RES[k] if q.r[k]>0 else "Your country has no %s. Pay 25 Credits instead."%RES[k]
			8:return "Your country pays 20 Credits to each other country (%d total), in starting seat order. If a financial reset is necessary, remaining payments are canceled."%(20*(g.s.players.size()-1))
			9:return "Your country gains 2 Prestige (2 score points)."
			10:return "Your country gains 60 Credits and may exchange 2 extra resource units this turn only."
			11:return "Your country moves back 3 stations to %s and resolves that landing. No Assembly crossing income."%g.board[posmod(int(q.pos)-3,36)].name
	match c:
		0:return "Your country gains 3 Energy."
		1:return "Your country gains 3 Materials."
		2:return "Your country gains 2 Knowledge."
		3:return "Choose for your country: gain 100 Credits OR 3 Prestige."
		4:return "Choose: gain 1 Knowledge OR spend 60 Credits and 1 Materials to earn 4 Prestige."+(" The paid option is unavailable with your current supplies." if not g.can_pay(i,60,[0,1,0]) else "")
		5:return "Your country loses 1 Knowledge because you have it. No choice." if q.r[2]>0 else "Your country has no Knowledge. Pay 30 Credits instead."
		6:return "Your country gains 3 Prestige (3 score points)."
		7:return "Your country gains 120 Credits."
		8:return "EVERY country gains 1 Knowledge; your country also gains 1 Prestige."
		9:return "Your country gains 1 Energy, 1 Materials and 1 Knowledge."
		10:return "Your country gains 80 Credits and 1 Knowledge."
		11:return "Choose: gain 50 Credits OR spend 1 Energy and 1 Knowledge to earn 5 Prestige."+(" The paid option is unavailable with your current supplies." if not g.can_pay(i,0,[1,0,1]) else "")
	return ""
static func action_text(g,a):
	var j=int(a.get("j",-1));var i=g.active()
	match a.t:
		"buy":return "Buy · "+money(g.board[int(g.s.pending.station)].price)
		"decline":return "Auction instead"
		"market_buy":return "Buy 1 %s · %s"%[RES[j],money(g.BUY[j])]
		"market_sell","sell":return "Sell 1 %s · +%s"%[RES[j],money(g.SELL[j])]
		"research":return "Research "+g.TECH[j]+" level "+str(int(g.p(i).tech[j])+1)
		"upgrade":return "Upgrade "+g.board[j].name
		"down":return "Remove one upgrade"
		"freeze":return "Freeze "+g.board[j].name
		"unfreeze":return "Reopen "+g.board[j].name
		"dip":return ["Aid Mission","Cultural Broadcast","Fee Waiver"][j]
		"card":
			if g.s.pending.deck=="dispatch":return "Continue"
			match int(g.s.pending.card):
				3:return "Gain 100 Credits" if a.v==0 else "Gain 3 Prestige"
				4:return "Gain 1 Knowledge" if a.v==0 else "Buy 4 Prestige"
				11:return "Gain 50 Credits" if a.v==0 else "Buy 5 Prestige"
			return "Continue"
		"choice":
			match g.s.pending.kind:
				"grant":return "Gain 100 Credits" if a.v==0 else "Gain 2 "+RES[int(a.v)-1]
				"expo":return "Gain 40 Credits" if a.v==0 else "Buy 4 Prestige"
				"inspection":return "Pay 50 Credits" if a.v==0 else "Spend 1 Knowledge"
		"auto":return "Auto Resolve"
		"skip":return "Continue"
		"waive":return "Use fee waiver"
		"pay_fee":return "Pay full fee"
	return a.label
static func research_benefit(j,l):
	return [["Gain 40 extra Credits each normal Assembly crossing.","Gain another 60 Credits per crossing; upgrades cost 20 fewer Credits."],["Gain 1 extra Knowledge each crossing.","Gain another Knowledge each crossing; immediately earn 2 Prestige."],["Diplomatic actions cost 20 fewer Credits.","Diplomatic actions cost another 20 fewer Credits; Aid Mission earns 1 extra Prestige."]][j][l-1]
static func detail(g,a):
	var i=g.active();var j=int(a.get("j",-1))
	match a.t:
		"research":
			var l=int(g.p(i).tech[j])+1
			return cost(g.research_cost(i,j,g.s.phase=="assembly"),[0,0,1+l])+" · "+research_benefit(j,l)+" +2 research points."
		"upgrade":
			var level=g.level(j)+1
			var fee=int(g.board[j].fee)*g.MULT[level]
			if int(g.s.headline)==2:fee=int(fee*3/4)
			return "Level %d → %d · %s. Landing fee %s → %s; crossing production %d → %d %s; +1 upgrade point before other score changes."%[level-1,level,cost(g.up_cost(i,j),g.up_res(j)),money(g.fee(j)),money(fee),1+g.effective(j),1+level,RES[int(g.board[j].resource)]]
		"down":return "%s · recover %s; lose one upgrade and its benefits."%[g.board[j].name,money(int(g.s.assets[j].paid[-1]/2))]
		"freeze":return "%s now; no fees, production or score until reopened."%money(int(g.board[j].price/2))
		"unfreeze":return "Pay %s to restore fees, production and score."%money(int(g.s.assets[j].freeze)+int(ceil(float(g.s.assets[j].freeze)/5)))
		"dip":
			var benefit=["Gain %d Prestige."%(4 if g.p(i).tech[2]==2 else 3),"Gain %d Prestige."%(4 if int(g.s.headline)==3 else 3),"Save up to 100 Credits on one future landing fee."][j]
			return cost(g.dip_cost(i,j),g.dip_res(j))+" · "+benefit
	return ""
