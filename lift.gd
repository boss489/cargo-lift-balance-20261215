extends RefCounted
const ARMS=[-2,-1,1,2]
const LEVELS=[[[1,1,1],[2,2,3],[1,0,-1,1]],[[1,2,1],[2,3,3],[1,-1,-1,-1]],[[3,2,1],[2,2,3],[1,-1,-1,-1]],[[2,2,1],[3,3,2],[1,-1,-1,-1]],[[3,1,2],[3,2,3],[1,-1,-1,-1]],[[3,3,1],[2,2,3],[1,-1,-1,-1]]]
var level=0
var state=[]
var history=[]
func start(i):
	level=i; state=LEVELS[i][2].duplicate(); history.clear()
func torque(s):
	var n=0
	for i in 3:
		if s[i+1]>=0: n+=ARMS[s[i+1]]*LEVELS[level][0][i]
	return n
func unloaded(s):
	var r=s.duplicate(); r[0]+=1
	for i in 3:
		if LEVELS[level][1][i]==r[0]: r[i+1]=-2
	return r
func next(s,a):
	if s[0]>=3 or a<0 or a>12: return []
	if a==12:
		if -1 in s or abs(torque(s))>1: return []
		var r=unloaded(s)
		return r if abs(torque(r))<=1 else []
	var i=int(a/4)+1; var slot=a%4
	if s[i]==-2 or slot in s.slice(1): return []
	var r=s.duplicate(); r[i]=slot; return r
func act(a):
	var r=next(state,a)
	if r.is_empty(): return false
	history.append(state); state=r; return true
func undo():
	if not history.is_empty(): state=history.pop_back()
func solve():
	var q=[[state,[]]]; var seen={}; var j=0
	while j<q.size():
		var entry=q[j]; j+=1
		if entry[0][0]==3: return entry[1]
		for a in 13:
			var r=next(entry[0],a)
			if r.is_empty() or seen.has(r): continue
			seen[r]=true; q.append([r,entry[1]+[a]])
	return []
