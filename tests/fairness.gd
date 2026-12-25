extends SceneTree
const G=preload("res://scripts/core/game.gd")
func _initialize():
	var wins=[0,0,0,0];var identity_wins=[0,0,0,0];var failures=0
	for seed in range(13000,13012):
		var expected=-1;var expected_score=-1
		for offset in range(4):
			var g=G.new();var seats=[]
			for i in range(4):seats.append({"name":str((i+offset)%4),"color":(i+offset)%4,"ai":2})
			g.start(seats,1,seed)
			var steps=0
			while g.s.phase!="results" and steps<30000:
				var a=g.ai_action()
				if a.is_empty() or not g.dispatch(a):failures+=1;break
				steps+=1
			if g.s.phase!="results":failures+=1;continue
			var w=int(g.s.winner);wins[w]+=1;identity_wins[int(g.p(w).name)]+=1
			if offset==0:expected=w;expected_score=g.score(w)
			elif w!=expected or g.score(w)!=expected_score:failures+=1
	print("ROTATION 48 matches starting seats ",wins," cosmetic identities ",identity_wins," failures ",failures)
	quit(1 if failures else 0)
