extends SceneTree
func _initialize():
	if not ResourceLoader.exists('res://lift.gd'):
		print('FAIL: lift model missing'); quit(1); return
	var m=load('res://lift.gd').new()
	for i in 6:
		m.start(i)
		var path=m.solve()
		if path.is_empty(): quit(2); return
		for a in path:
			var old=m.state.duplicate()
			if not m.act(a): quit(3); return
			var new_state=m.state.duplicate()
			m.undo()
			if m.state!=old or not m.act(a) or m.state!=new_state: quit(4); return
		if m.state!=[3,-2,-2,-2]: quit(5); return
		print('PASS route + undo ',i+1,' actions ',path)
	m.start(0)
	if m.next([1,0,1,-1],8)!=[] or m.next([1,0,1,3],12)!=[]: quit(6); return
	print('PASS occupancy and unsafe post-unload rejection'); quit(0)
