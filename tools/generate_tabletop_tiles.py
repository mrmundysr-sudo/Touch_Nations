from pathlib import Path
import math
OUT=Path('assets/tiles')
INK='#213d4a'; PAL=['#3f9b74','#e3ad35','#d4754e','#3b9fbe','#8771c6','#d56c9e']
def rect(x,y,w,h,c,rx=0,stroke=INK,sw=2): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}" stroke="{stroke}" stroke-width="{sw}"/>'
def poly(pts,c,stroke=INK,sw=2): return f'<polygon points="{pts}" fill="{c}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round"/>'
def path(d,c='none',stroke=INK,sw=2): return f'<path d="{d}" fill="{c}" stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
def circ(x,y,r,c,stroke=INK,sw=2): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" stroke="{stroke}" stroke-width="{sw}"/>'
def line(x,y,X,Y,c=INK,sw=3):return path(f'M{x} {y}L{X} {Y}','none',c,sw)
def prism(x,y,w,h,c):
 return poly(f'{x},{y} {x+w},{y} {x+w},{y+h} {x},{y+h}',c)+poly(f'{x},{y} {x+10},{y-6} {x+w+10},{y-6} {x+w},{y}', '#fff2cc')+poly(f'{x+w},{y} {x+w+10},{y-6} {x+w+10},{y+h-6} {x+w},{y+h}', '#88979a')
def platform(c):
 return poly('7,66 48,45 89,66 48,89','#cbb68a')+poly('7,61 48,40 89,61 48,83',c)+poly('7,61 7,66 48,89 48,83','#8c795c')+poly('48,83 48,89 89,66 89,61','#ac956b')
def tree(x,y,col='#4b9862'):
 return rect(x-2,y,4,18,'#936d4f',1,INK,1.5)+circ(x,y-2,9,col)
def turbine(x,y,h=44):
 return line(x,y,x,y-h,'#f9f2df',5)+circ(x,y-h,4,'#c5a04c')+''.join(line(x,y-h,x+math.cos(a)*18,y-h+math.sin(a)*18,'#e8d9ad',5) for a in [-math.pi/2,math.pi/6,5*math.pi/6])
def windows(x,y,n=3):
 return ''.join(rect(x+i*11,y,6,8,'#f4dca2',1,INK,1) for i in range(n))
def building(x,y,w,h,c):
 return prism(x,y,w,h,c)+windows(x+5,y+6,min(3,int((w-5)/11)+1))
icons={}
# 18 distinct concessions, no borrowed artwork.
icons[1]=platform('#78b78b')+''.join(path(f'M{21+i*10} {59-i*5}L{48+i*9} {75-i*5}','none','#347b51',5) for i in range(4))+prism(21,30,22,26,'#dc9954')+poly('18,31 32,18 46,31','#c86a43')+rect(28,43,9,13,'#f4e5af')
icons[3]=platform('#8bb9c2')+poly('17,56 48,42 79,56 48,75','#4c9eb2')+path('M21 58q10 -6 20 0t20 0t14 0','none','#d4e8e7',3)+poly('35,54 53,43 66,50 54,63 34,62','#f8d78e')+line(46,49,46,22,INK,3)+poly('46,22 46,43 64,43','#ebeee5')+path('M26 67q10 -8 22 0t19 0','none','#d4e8e7',3)
icons[5]=platform('#8abd87')+rect(24,37,47,29,'#a7d8b2',3)+poly('19,38 47,17 76,38','#d8efe0')+line(47,18,47,65,INK,2)+line(19,38,76,38,INK,2)+tree(35,50)+tree(59,50,'#74a258')
icons[7]=platform('#d9bf74')+poly('20,50 43,35 68,48 45,64','#466a8b')+poly('26,38 48,20 78,36 56,56','#638fb7')+path('M33 34L64 50M40 28L70 44M43 32L66 24M37 41L60 33','none','#e0eced',2)+line(48,63,48,72,INK,3)+circ(73,18,10,'#efc65c',INK,1.5)
icons[9]=platform('#8abfc9')+path('M12 61q10 -6 20 0t20 0t20 0','none','#e1f2f0',4)+turbine(30,63,37)+turbine(63,58,42)
icons[11]=platform('#d7cb8f')+poly('17,61 30,18 42,61','#c9d8d8')+poly('54,61 67,21 80,61','#b4c9cc')+path('M25 37L36 37M22 49L39 49M61 39L73 39M58 51L77 51M30 18L67 21M25 37L73 39','none','#435d65',3)+rect(37,53,21,15,'#e6aa46',2)
icons[13]=platform('#d0af8e')+building(20,36,46,28,'#c66d50')+rect(56,17,11,34,'#a6bac0',1)+rect(34,21,9,22,'#a6bac0',1)+path('M60 14q-8 -9 4 -10t11 1','none','#b7c2bc',5)+poly('18,36 29,23 41,36 52,23 65,36','#e5b27b')
icons[15]=platform('#d6b394')+prism(17,46,28,20,'#d6926b')+prism(46,40,29,20,'#c4714d')+prism(30,24,28,22,'#e0a773')+path('M35 30h18M22 52h18M51 47h18','none','#f7e6c5',3)
icons[17]=platform('#c7b49a')+prism(18,43,47,20,'#b6c8c9')+poly('42,25 49,12 56,25 56,55 42,55','#e7e5d9')+poly('42,45 33,59 42,57','#c66d50')+poly('56,45 65,59 56,57','#c66d50')+circ(49,32,4,'#3f8bb3')+path('M46 56l3 14 4-14','#e6ad47')
icons[19]=platform('#91b6be')+path('M14 69L77 39M24 76L87 46','#8b918b',INK,3)+prism(19,38,28,24,'#4c8da6')+prism(47,28,29,24,'#d5ac61')+circ(28,65,5,'#385867')+circ(47,56,5,'#385867')+circ(67,52,5,'#385867')+windows(23,43,2)
icons[21]=platform('#92b8bf')+poly('13,42 39,32 51,15 59,15 58,33 84,36 88,42 58,46 62,61 55,61 45,48 20,48','#e6e8de')+rect(22,57,24,13,'#c9ad73',1)+path('M27 57v13M41 57v13','none',INK,2)
icons[23]=platform('#9ab9c2')+path('M13 46L83 46M21 46V71M75 46V71','none','#4c7285',6)+path('M16 45Q48 8 80 45','none','#4c7285',5)+line(48,18,48,46,'#748c95',3)+line(32,27,32,46,'#748c95',2)+line(64,27,64,46,'#748c95',2)+rect(28,35,40,15,'#d9a95c',4)+windows(33,38,3)
icons[25]=platform('#a9a3c7')+building(20,37,55,30,'#8b87b7')+poly('15,37 47,18 80,37','#e1dbe8')+circ(48,26,6,'#d4a852')+rect(42,48,12,18,'#e7e4d7',2)
icons[27]=platform('#b4aecf')+path('M27 16Q80 32 27 69M69 16Q16 32 69 69','none','#8b6fb6',7)+''.join(line(x,y,X,y,'#d8a956',3) for x,X,y in [(33,63,22),(39,57,34),(39,57,47),(32,64,60)])+circ(48,75,5,'#e7d4f0')
icons[29]=platform('#a5a9cf')+line(48,63,48,34,'#d4d6e3',8)+poly('20,25 67,16 75,43 49,55 24,45','#b7cfe0')+path('M20 25Q29 57 67 16','none','#f2ebde',4)+line(48,35,66,17,INK,3)+circ(73,14,5,'#e5b65c')
icons[31]=platform('#c7a8bd')+prism(22,36,53,28,'#b9769c')+rect(30,43,35,17,'#f0dfcb',2)+poly('34,29 74,21 76,33 36,41','#333f4a')+path('M45 27l5 8M57 24l5 8M69 22l5 8','none','#f4eddd',3)+circ(47,51,5,'#c98fae')
icons[33]=platform('#cbaec0')+path('M18 41Q48 11 78 41L78 61Q48 83 18 61Z','#bd7f9e')+path('M24 42Q48 22 72 42M24 50Q48 30 72 50M24 58Q48 38 72 58','none','#f2dbc9',4)+rect(37,52,22,18,'#e5b95e',1)
icons[35]=platform('#c8b4c5')+poly('12,35 48,15 84,35','#d6a4bf')+rect(18,35,60,9,'#e8d5bd',1)+''.join(rect(x,44,8,28,'#f0e1d0',1) for x in [23,37,51,65])+rect(17,71,62,5,'#b97c9e',1)
# Special stations each get a pictogram on the same visual footing.
icons['assembly']=platform('#b7c8be')+circ(48,33,24,'#4c9ba7')+path('M25 33h46M48 9q-23 24 0 48M48 9q23 24 0 48','none','#dceae1',2.5)+rect(29,61,38,8,'#d2a75b',2)
icons['gateway']=platform('#c4d2cd')+poly('18,65 18,21 31,21 31,65','#d6c19b')+poly('64,65 64,21 78,21 78,65','#d6c19b')+poly('13,21 48,8 83,21 83,30 13,30','#bc9a5d')+path('M31 42h28l-9-9M59 42l-9 9','none','#397f8f',4)
icons['dispatch']=platform('#a7c4cd')+rect(16,24,64,43,'#eae3d0',4)+path('M17 26L48 49 79 26M17 66L38 46M79 66L58 46','none','#4e7887',3)+circ(48,49,6,'#c88a54')
icons['breakthrough']=platform('#b2aec8')+path('M28 35q0-25 20-25t20 25q0 10-10 22v8H38v-8q-10-12-10-22Z','#f6d984')+rect(37,65,22,9,'#8992a0',2)+path('M38 42l10 9 10-9M48 50v15','none','#d09d48',3)
icons['market']=platform('#b5c9b7')+rect(18,42,60,30,'#b28d5d',2)+path('M13 42l8-19h54l8 19Z','#e2c58f')+''.join(poly(f'{21+i*13},23 {27+i*13},23 {34+i*13},42 {23+i*13},42','#468e78',INK,1) for i in range(4))+rect(29,53,16,13,'#9dcaac')+rect(49,51,18,21,'#e3cf9c')
icons['tax']=platform('#d5c3a4')+rect(21,20,45,50,'#ece8d8',3)+rect(28,16,31,10,'#b6b295',2)+path('M31 35h25M31 45h20M31 55h14','none','#758687',3)+circ(68,58,12,'#e1ad47')+path('M68 51v14M63 54h9M63 62h9','none','#855b30',2)
icons['grant']=platform('#cbd0b5')+rect(19,43,58,27,'#c9a364',3)+rect(25,32,46,13,'#e5c786',3)+circ(48,26,15,'#edc257')+poly('48,13 51,22 61,22 53,28 56,38 48,32 40,38 43,28 35,22 45,22','#fff0bd',INK,1)
icons['inspection']=platform('#bbcbcb')+rect(20,18,41,50,'#f0eee1',3)+path('M29 33h21M29 44h14M29 55h13','none','#819598',3)+circ(65,43,13,'#94c2ce')+line(72,53,84,68,INK,6)
icons['expo']=platform('#cbb8c7')+poly('17,36 48,13 79,36 73,68 23,68','#ce9db7')+path('M17 36h62M30 36l8 32M66 36l-8 32','none','#f1dbc8',3)+circ(48,26,6,'#e7bd65')+rect(40,49,16,19,'#6d6387',3)
for k,body in icons.items():
 fn=f'{int(k):02d}' if isinstance(k,int) else k
 (OUT/(fn+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">'+body+'</svg>\n')
