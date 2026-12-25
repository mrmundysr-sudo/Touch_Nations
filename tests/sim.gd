extends SceneTree
const Game=preload("res://scripts/core/game.gd")
func _initialize():
	var bad=0
	var stats={"matches":0,"turns":0,"actions":0,"purchases":0,"upgrades":0,"research":0,"trades":0,"resets":0,"early":0,"researchII":0,"complete":0,"score":0,"seats":[0,0,0,0]}
	for n in range(200):
		var g=Game.new()
		var seats=[]
		for i in range(2+n%3):seats.append({"name":"Nation %d"%i,"color":i,"ai":1+(int(n/3)%3)})
		g.start(seats,int(n/9)%3,10000+n)
		var steps=0
		while g.s.phase!="results" and steps<30000:
			var a=g.ai_action()
			if a.is_empty() or not g.dispatch(a):
				print("STUCK seed=",n+10000," phase=",g.s.phase," action=",a);bad+=1;break
			steps+=1
			for p in g.s.players:
				if p.cash<0 or p.r.any(func(x):return x<0 or x>15):
					print("INVALID BALANCE ",n);bad+=1;break
			if g.s.round>g.s.limit:bad+=1;break
			var claimed={}
			for i in range(g.s.players.size()):
				for id in g.p(i).goals:
					if claimed.has(id):bad+=1
					claimed[id]=true
				if g.score(i)<0:bad+=1
			if claimed.size()!=g.s.claimed.size():bad+=1
			for asset in g.s.assets:
				if asset.owner< -1 or asset.owner>=g.s.players.size() or asset.paid.size()>3 or asset.freeze<0 or (asset.owner<0 and (asset.freeze>0 or asset.paid.size()>0)) or (asset.freeze>0 and asset.paid.size()>0):bad+=1
			# Save round trip during every phase encountered.
			if steps%31==0:
				var h=Game.new()
				if not h.restore(JSON.parse_string(JSON.stringify(g.snapshot()))):
					bad+=1;break
				g=h
		if g.s.phase!="results":bad+=1;print("NO RESULTS ",n," steps ",steps);break
		stats.matches+=1;stats.actions+=steps;stats.early+=1 if g.s.early else 0
		stats.score+=g.score(int(g.s.winner));stats.seats[int(g.s.winner)]+=1
		var tech=false;var group=false
		for i in range(g.s.players.size()):
			var p=g.p(i);stats.turns+=p.stats.turns;stats.purchases+=p.stats.buys;stats.upgrades+=p.stats.upgrades;stats.research+=p.stats.research;stats.trades+=p.stats.trade;stats.resets+=p.stats.reset
			tech=tech or 2 in p.tech;group=group or g.has_group(i)
		stats.researchII+=1 if tech else 0;stats.complete+=1 if group else 0
		if n%20==0:print("progress ",n+1," / 200")
	print("SIM ",JSON.stringify(stats)," failures=",bad)
	quit(1 if bad else 0)
