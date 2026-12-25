"""Original landscape deed plates. SVG sources remain editable."""
from pathlib import Path
import math
OUT=Path('assets/plates')
OUT.mkdir(exist_ok=True)
def rect(x,y,w,h,c,stroke='none',sw=1,rx=0): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}" stroke="{stroke}" stroke-width="{sw}"/>'
def poly(p,c,s='#344b50',sw=1.3):return f'<polygon points="{p}" fill="{c}" stroke="{s}" stroke-width="{sw}" stroke-linejoin="round"/>'
def path(d,c='none',s='#344b50',sw=1.5):return f'<path d="{d}" fill="{c}" stroke="{s}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
def circ(x,y,r,c,s='none',sw=1):return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" stroke="{s}" stroke-width="{sw}"/>'
def line(x,y,X,Y,c='#344b50',sw=1.5):return path(f'M{x} {y}L{X} {Y}','none',c,sw)
def cloud(x,y):return path(f'M{x} {y}q5 -8 13 -5q7 -9 15 -1q11 -2 12 7H{x}Z','#f7ecd6','none')
def scene(sky,far,land,sun='#f9e5a4'):
 return rect(0,0,160,100,sky)+circ(128,18,13,sun)+cloud(10,17)+path('M0 52L27 26 49 40 76 24 104 49 132 32 160 46V100H0Z',far,'none')+path('M0 61Q37 46 70 54T160 54V100H0Z',land,'none')
def block(x,y,w,h,face,roof,side):
 return poly(f'{x},{y} {x+12},{y-7} {x+w+12},{y-7} {x+w},{y}',roof)+poly(f'{x+w},{y} {x+w+12},{y-7} {x+w+12},{y+h-7} {x+w},{y+h}',side)+rect(x,y,w,h,face,'#344b50',1.3)
def windows(x,y,n,step=13):
 return ''.join(rect(x+i*step,y,8,9,'#c2e1df','#365760',.8) for i in range(n))
def tree(x,y,s=1):
 return f'<g transform="translate({x} {y}) scale({s})">'+rect(-2,-16,4,19,'#80654a')+poly('-12,-9 0,-37 12,-9','#386b5a','#285a4c',1)+poly('-10,-17 0,-39 6,-17','#588a61','none')+'</g>'
def rows():
 return ''.join(path(f'M{31+i*14} 54L{2+i*26} 100','none','#d6d49a',5) for i in range(8))
def barn(x,y):
 return rect(x,y,43,34,'#b65b43','#754b38',1.8)+poly(f'{x-5},{y} {x+21},{y-20} {x+47},{y}','#f3dfae')+rect(x+15,y+13,14,21,'#744f40')+rect(x+5,y+8,8,10,'#f2e0b0')+rect(x+31,y+8,8,10,'#f2e0b0')
def turbine(x,y,h):
 return line(x,y,x,y-h,'#f2e7cf',4)+''.join(path(f'M{x} {y-h}L{x+math.cos(a)*22} {y-h+math.sin(a)*22}L{x+math.cos(a+.19)*9} {y-h+math.sin(a+.19)*9}Z','#f4e8cf','#718887',.8) for a in [-1.5,.59,2.68])+circ(x,y-h,3,'#c4a160')
def water():
 return rect(0,55,160,45,'#4b94a8')+''.join(path(f'M{x} {y}q7 -2 14 0t14 0','none','#9dd2ce',1.5) for x,y in [(5,63),(57,70),(110,58),(16,85),(100,91),(65,97)])
p={}
p[1]=scene('#d8e7d4','#91b7a1','#7ca365')+rows()+barn(77,40)+rect(128,41,13,34,'#c4c1a6','#687a6a',1,6)+tree(16,58,.8)+tree(33,54,.6)
p[3]=scene('#c6e4e1','#7ca5a5','#6faaa3')+water()+''.join(poly(f'{x},65 {x+22},57 {x+37},65 {x+14},76','#c8b17a')+path(f'M{x+4} 66l15 -6 13 5 -16 7Z','none','#2c6576',1.8) for x in [5,58,110])+poly('67,88 94,79 108,83 97,94 68,94','#d6a965')+rect(83,75,12,9,'#e9e2c8','#4a6670')+line(87,75,87,59)
p[5]=scene('#d5e5ce','#91b49c','#82a562')+rows()+poly('25,53 80,25 139,50 83,81','#d8e9d0')+poly('25,53 25,75 83,97 83,81','#a4d1ad')+poly('83,81 139,50 139,71 83,97','#83b5a1')+''.join(line(25+i*14,53-i*7,25+i*14,75+i*5,'#5c8d79',1.6) for i in range(5))+line(80,25,83,81,'#5c8d79',2)+line(25,53,83,81,'#5c8d79',2)+tree(12,83,.9)
p[7]=scene('#e7dfb6','#b9b78f','#b5ac73')
for y in [46,63,80]:
 for x in [17,62,107]:
  p[7]+=poly(f'{x},{y} {x+34},{y-8} {x+45},{y+7} {x+11},{y+15}','#41698d','#283e59',1)+line(x+6,y+7,x+39,y,'#c2d8df',.8)+line(x+17,y-4,x+28,y+11,'#c2d8df',.8)+line(x+22,y+13,x+22,y+18,'#4c625e',2)
p[9]=scene('#c8e2df','#87acaa','#97bcaa')+water()+path('M0 100V83l24 -12 13 -2 6 31Z','#acb28d','none')+turbine(40,76,43)+turbine(91,82,58)+turbine(140,74,36)
p[11]=scene('#d9dcbf','#9ea99a','#b1b28b')+block(50,48,63,35,'#d4c5a4','#f8e7b8','#9a9f8c')+windows(56,59,4)+''.join(path(f'M{x} 82L{x+12} 20 {x+23} 82M{x+5} 62h13M{x+8} 45h7M{x+12} 20h{X-x}','none','#52666a',2.2) for x,X in [(10,50),(125,148)])+path('M22 22Q72 45 137 22M17 45Q74 63 142 45','none','#53666a',1.5)
p[13]=scene('#e0d9c2','#a7ac9f','#b2ab83')+rect(20,49,108,43,'#af7159','#604a41',1.5)+poly('16,49 41,32 56,49 77,32 94,49 115,32 134,49','#d7a36e')+windows(28,59,7)+rect(43,24,12,25,'#805f51','#604a41')+rect(108,16,13,35,'#805f51','#604a41')+path('M49 20q-20 -4 -2 -10q23 -12 32 1M115 12q-18 -4 -10 -10','none','#a1a49b',7)+rect(67,75,21,17,'#515c57')
p[15]=scene('#e1ded0','#a5b3b0','#b9ae89')+block(20,49,43,38,'#c58a58','#f2d9a3','#a16f4e')+block(78,43,49,42,'#a96345','#e7b78a','#8e624d')+windows(25,59,3)+windows(84,53,3)+line(19,29,144,29,'#d2a75b',4)+line(144,29,144,81,'#6b7a6e',4)+line(91,29,91,45,'#5b6f68',2)+rect(70,83,67,12,'#777d73')
p[17]=scene('#d9dfd6','#a0b0ab','#b1b59a')+block(9,48,87,39,'#b9c6c2','#f0e7c9','#8a9d9c')+rect(23,59,56,28,'#526c72')+path('M101 82V35L111 13 121 35V82Z','#f1efe2','#60737a',1.5)+circ(111,42,5,'#5d99ae')+poly('101,61 91,83 101,77','#b95c45')+poly('121,61 132,83 121,77','#b95c45')+line(136,19,136,90,'#748783',3)+line(121,20,136,20,'#748783',2)
p[19]=scene('#cae1df','#8faca5','#9eb9aa')+water()+poly('0,58 110,58 143,72 12,72','#b7b5a2')+rect(17,73,123,15,'#3f7186','#294d62',1,4)+rect(26,61,35,15,'#d5aa61','#5b786e')+rect(64,61,38,15,'#b7644e','#5b786e')+rect(105,65,26,11,'#e4d7b5','#5b786e')+line(26,56,26,22,'#bc8f4e',4)+line(26,22,83,22,'#bc8f4e',4)+line(76,22,76,51,'#617873',2)
p[21]=scene('#d2e4e2','#8baba6','#a9b6a4')+poly('0,84 160,58 160,96 0,100','#858e8c')+path('M10 94L150 73','none','#f4e4bb',2)+poly('24,51 79,45 103,22 112,25 104,45 141,47 149,53 105,57 111,77 100,77 83,58 31,60','#efead7')+block(9,26,38,17,'#b2cace','#e8dcb3','#87989b')+windows(12,30,3,10)
p[23]=scene('#d0e2e0','#88a9a5','#aac0a8')+water()+path('M8 79V44Q80 -5 152 44V78M8 63H152','none','#567987',5)+''.join(line(x,41-18*math.sin(x*math.pi/160),x,63,'#6a8a91',2) for x in [24,46,68,90,112,134])+rect(34,49,87,13,'#d9a764','#435e69',1,5)+windows(41,51,5,14)+line(13,65,147,65,'#d3b78a',2)
p[25]=scene('#deddeb','#a0a6b3','#aab7a3')+block(20,43,110,43,'#b3b5c7','#e9e5e2','#868ea5')+poly('16,44 76,14 137,44','#e5dece')+rect(67,52,23,34,'#6f88a1','#46596f')+windows(28,58,3)+windows(95,58,2)+circ(76,31,8,'#d8ad64','#535e78')+tree(8,87,.65)+tree(147,86,.66)
p[27]=scene('#dce3e7','#a3a8c0','#a6b7a7')+block(14,56,132,31,'#a7bfca','#ede5da','#8395ae')+rect(51,25,57,38,'#e2e4e3','#687c97')+path('M66 31Q101 44 66 58M94 31Q59 44 94 58','none','#8e73af',4)+path('M70 35h20M75 41h10M75 48h10M70 54h20','none','#d2aa65',1.6)+windows(21,66,9)
p[29]=scene('#c3d7df','#829cac','#96ada5')+block(13,63,63,25,'#b5bdc6','#e5e6d9','#899da9')+windows(18,70,4)+line(104,86,104,48,'#d9d7d0',8)+poly('62,25 127,14 149,47 103,58 83,48','#d5e2e1')+path('M62 25Q82 76 149 47','none','#748eaa',2)+line(105,46,130,19,'#6b7c94',2.5)+circ(130,19,4,'#dbb266')
p[31]=scene('#e8d5d6','#b4a1ae','#b3b8a4')+block(13,40,126,50,'#ae7594','#e5ccbe','#875c7d')+rect(23,52,106,25,'#ece2c9')+rect(27,55,35,19,'#3d5e70')+circ(45,64,7,'#e5b66b')+rect(78,56,43,17,'#687a92')+line(73,52,73,77,'#bd829a',3)+rect(57,80,29,10,'#6d6b85')
p[33]=scene('#e3d7da','#b6a8ae','#aab6a2')+path('M9 59Q80 -1 151 59V85H9Z','#c58fab','#775b78',1.7)+path('M14 60Q80 13 146 60M21 70Q80 31 139 70M31 79Q80 51 129 79','none','#f0dfc9',3)+rect(60,66,40,20,'#e6c777','#775b78')+tree(11,89,.6)+tree(148,89,.6)
p[35]=scene('#e9d9d0','#b9a8a8','#b2b79e')+poly('13,40 80,11 147,40','#d3a3b6')+rect(20,41,120,8,'#f4e5ce','#927b8b',1.5)+''.join(rect(x,50,12,33,'#f1e2cb','#927b8b',1) for x in [27,50,73,96,119])+rect(19,84,122,6,'#b68a95','#927b8b')+rect(12,91,137,5,'#d9c3ad')
for j,body in p.items():
 (OUT/f'{j:02}.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="160" height="100" viewBox="0 0 160 100">'+body+'</svg>\n')
