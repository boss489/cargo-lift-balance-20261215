extends Node2D
var FONT=FontVariation.new()
const MODEL=preload('res://lift.gd')
const INK=Color('#10283a')
const SEA=Color('#214657')
const PAPER=Color('#f4eacf')
const GOLD=Color('#ffbf68')
const MINT=Color('#86dec6')
const RED=Color('#ff9982')
const NAMES=['맞은편','첫 선적','중량물','쌍둥이','갈림길','마지막 당직']
const SLOT=['좌 2','좌 1','우 1','우 2']
var m=MODEL.new(); var screen='title'; var sel=-1; var msg=''; var targets=[]; var focus=-1
var mute=false; var calm=false; var cleared=0; var tilt=0.; var rise=0.; var wide=false; var ui=Vector2.ZERO
var audio=AudioStreamPlayer.new(); var cfg=ConfigFile.new()
func _ready():
	FONT.base_font=preload('res://Harbor.ttf'); FONT.variation_embolden=0.65
	cfg.load('user://shift.cfg'); mute=cfg.get_value('desk','mute',false); calm=cfg.get_value('desk','calm',false); cleared=cfg.get_value('desk','cleared',0)
	m.start(0); add_child(audio); get_viewport().size_changed.connect(layout); layout()
func save():
	cfg.set_value('desk','mute',mute); cfg.set_value('desk','calm',calm); cfg.set_value('desk','cleared',cleared); cfg.save('user://shift.cfg')
func layout():
	var s=get_viewport_rect().size; wide=s.x/s.y>1.1
	var base=Vector2(768,470) if wide else Vector2(368,654); var k=minf(s.x/base.x,s.y/base.y); scale=Vector2.ONE*k; position=(s-base*k)*0.5; ui=Vector2(392,0) if wide else Vector2(0,204); queue_redraw()
func _process(dt):
	var goal=clampf(m.torque(m.state)*0.045,-0.19,0.19); var before=tilt; tilt=goal if calm else move_toward(tilt,goal,dt*1.3)
	if rise>0 or before!=tilt: rise=maxf(0,rise-dt*2); queue_redraw()
func bell(high):
	if mute: return
	var w=AudioStreamWAV.new(); var data=PackedByteArray(); data.resize(2646); w.mix_rate=11025; w.format=AudioStreamWAV.FORMAT_8_BITS
	for j in data.size():
		var t=j/11025.; data[j]=int(45*exp(-20*t)*sin(TAU*(740 if high else 370)*t))&255
	w.data=data; audio.stream=w; audio.play()
func txt(p,t,n=16,c=PAPER): draw_string(FONT,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
func box(x,y,w,h,c): draw_rect(Rect2(x,y,w,h),c)
func button(x,y,w,h,t,id,accent=false):
	var r=Rect2(ui+Vector2(x,y),Vector2(w,h)); var c=GOLD if accent else SEA
	draw_rect(r,c); draw_rect(r,MINT if focus==targets.size() else c,false,2); draw_string(FONT,r.position+Vector2(0,h/2+6),t,HORIZONTAL_ALIGNMENT_CENTER,w,16,INK if accent else PAPER); targets.append([r,id])
func harbor():
	var y=80 if wide else 0; draw_set_transform(Vector2(0,y)); box(8,6,352,192,INK); draw_circle(Vector2(308,48),20,GOLD)
	for j in 13:
		var h=14+(j*31)%57; box(10+j*27,162-h,24,h,SEA); box(14+j*27,166-h,3,5,GOLD)
	box(8,162,352,35,Color('#173948')); txt(Vector2(16,31),'제3부두   /   야간 하역반',15,MINT)
	var mid=Vector2(184,143+rise*12); var dy=sin(tilt)*130
	for j in [-1,1]:
		var tip=mid+Vector2(j*130,j*dy); draw_line(Vector2(tip.x,8),tip,GOLD,2); draw_circle(Vector2(tip.x,15),7,SEA)
	draw_set_transform(Vector2(0,y)+mid,tilt); box(-141,0,282,8,GOLD); box(-132,8,264,4,SEA)
	for j in 3:
		var s=m.state[j+1]; if s<0: continue
		var x=-114+s*63; box(x,-39,51,38,[Color('#bd764d'),Color('#508c87'),Color('#7789a7')][j]); draw_line(Vector2(x+2,-37),Vector2(x+49,-3),INK,2); box(x+12,-31,26,23,PAPER); txt(Vector2(x+19,-14),'ABC'[j],16,INK)
	draw_set_transform(Vector2.ZERO); if wide: txt(Vector2(19,321),'하역 일지   /   제 %02d 호' % (m.level+1),19,GOLD)
func _draw():
	targets.clear(); harbor(); var o=ui
	if screen=='title' or screen=='help' or screen=='levels' or screen=='win' or screen=='loss':
		var title={'title':'화물 균형실','help':'운전 수첩','levels':'작업표 선택','win':'배송 완료','loss':'안전 제동'}[screen]; txt(o+Vector2(14,43),title,34,GOLD)
		if screen=='levels':
			for j in 6: button(12+174*(j%2),75+62*int(j/2),166,52,('%02d  '%(j+1))+NAMES[j]+(' ✓' if cleared&(1<<j) else ''),'l'+str(j))
			button(12,275,340,48,'첫 화면','title'); return
		var lines=[]
		match screen:
			'title': lines=['바다가 잠든 사이, 부두는 깨어 있다.','세 상자를 싣고 3층까지 운행하세요.']
			'help': lines=['① 화물을 고른 뒤 빈 칸을 누르세요.','② 무게 × 중심 거리로 기울기가 변해요.','③ 출발 전과 하역 후 모두 차이 1 이하!','목적 층에 닿으면 자동으로 내립니다.']
			'win': lines=[NAMES[m.level]+' 작업표에 도장을 찍었습니다.','완료한 작업표는 이 기기에 저장됩니다.']
			'loss': lines=[msg,'화물 배치를 바꾸고 다시 출발하세요.']
		for j in lines.size(): txt(o+Vector2(15,91+j*29),lines[j],16)
		button(12,211,340,52,{'title':'당직 시작','help':'첫 작업 시작','win':'작업표 선택','loss':'배치로 돌아가기'}[screen],{'title':'help','help':'l0','win':'levels','loss':'back'}[screen],true)
		button(12,275,340,48,'작업표 선택' if screen!='win' else '첫 화면','levels' if screen!='win' else 'title'); settings(); return
	var s=m.state; var t=m.torque(s); txt(o+Vector2(12,28),'%02d  %s   /   %d층'%[m.level+1,NAMES[m.level],s[0]],21)
	var c=MINT if abs(t)<=1 else RED; txt(o+Vector2(12,57),'기울기  %+d   %s'%[t,'왼쪽' if t<0 else ('오른쪽' if t>0 else '수평')],18,c); box(o.x+215,o.y+44,132,6,SEA); box(o.x+278+clampf(t,-6,6)*10,o.y+39,6,16,c)
	for j in 3:
		button(12+j*115,78,108,54,'%s  %d㎏  %d층'%['ABC'[j],m.LEVELS[m.level][0][j],m.LEVELS[m.level][1][j]] if s[j+1]!=-2 else '하역 완료','c'+str(j),sel==j)
	for j in 4:
		var occ=s.slice(1).find(j); button(12+j*86,145,80,50,SLOT[j]+(' · '+ 'ABC'[occ] if occ>=0 else ''),'s'+str(j))
	txt(o+Vector2(12,223),msg,15,GOLD); button(12,239,340,48,'다음 층으로   ↑','up',true)
	for j in 4: button(12+j*86,299,80,46,['되돌림','초기화','힌트','작업표'][j],['undo','reset','hint','levels'][j]);
	settings()
func settings():
	button(12,365,166,46,'소리: '+('끔' if mute else '켬'),'mute'); button(186,365,166,46,'움직임: '+('줄임' if calm else '기본'),'calm')
func action(id):
	focus=-1
	if id.begins_with('l') and id.length()==2 or id=='reset':
		m.start(m.level if id=='reset' else int(id.substr(1))); screen='play'; sel=1 if m.level==0 else -1; msg='B를 오른쪽 바깥 칸에 놓으세요.' if m.level==0 else '화물을 고른 뒤 빈 칸을 누르세요.'
	elif id.begins_with('c') and id.length()==2:
		var j=int(id.substr(1)); if m.state[j+1]!=-2: sel=j; msg='빈 칸을 선택하세요.'
	elif id.begins_with('s') and id.length()==2:
		if sel>=0 and m.act(sel*4+int(id.substr(1))): bell(false); msg='배치 완료 · 출발 전 균형을 확인하세요.'; sel=-1
		else: msg='화물을 고르고 비어 있는 칸을 누르세요.'
	elif id=='up':
		if m.act(12):
			sel=-1; rise=0. if calm else 1.; bell(true); msg='자동 하역 완료 · 다음 층으로 이동하세요.'
			if m.state[0]==3: screen='win'; cleared|=1<<m.level; save()
		else:
			screen='loss'; msg='대기 화물이 남았습니다.' if -1 in m.state else ('출발 기울기가 너무 큽니다.' if abs(m.torque(m.state))>1 else '하역 후 기울기가 너무 큽니다.')
	elif id=='undo': m.undo(); sel=-1; msg='직전 상태입니다.'
	elif id=='hint':
		var p=m.solve(); if not p.is_empty(): msg='힌트: 다음 층으로 이동하세요.' if p[0]==12 else '힌트: %s → %s 칸'%['ABC'[int(p[0]/4)],SLOT[p[0]%4]]
	elif id=='mute': mute=not mute; save(); bell(false)
	elif id=='calm': calm=not calm; save()
	elif id=='back': screen='play'; msg='배치를 확인하세요.'
	else: screen=id
	queue_redraw()
func _input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		for b in targets:
			if b[0].has_point(to_local(e.position)): action(b[1]); return
	if e is InputEventKey and e.pressed and not e.echo and not targets.is_empty():
		if e.keycode in [KEY_TAB,KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP]: focus=posmod(focus+(-1 if e.shift_pressed or e.keycode in [KEY_LEFT,KEY_UP] else 1),targets.size()); queue_redraw()
		elif e.keycode in [KEY_ENTER,KEY_SPACE]: action(targets[maxi(0,focus)][1])
