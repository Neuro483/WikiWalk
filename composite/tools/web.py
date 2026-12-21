from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import math
folder=Path(__file__).resolve().parents[1]/'net'
def text(x,y,s,size=16,color='#242431',serif=False,bold=False,anchor='la'):
 f='DejaVu'+('Serif' if serif else 'Sans')+('-Bold' if bold else '')
 d.text((x,y),s,font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/'+f+'.ttf',size),fill=color,anchor=anchor)
def box(x,y,w,h,c):d.rectangle((x,y,x+w,y+h),fill=c)
def line(a,b,c,width=1):d.line([a,b],fill=c,width=width)
def save(name):img.save(folder/(name+'.raw'),format='PNG')
blue='#1439ac';cream='#ffebad'
for state in range(5):
 img=Image.new('RGB',(512,360),'#efefd9');d=ImageDraw.Draw(img)
 box(0,0,512,24,'#132878');text(7,3,'W   |   Википедия    •    Свободная энциклопедия',14,'white',False,True)
 box(486,3,21,17,'#b3b8c2');text(490,1,'×',16)
 box(0,24,512,37,'#c7c5be');text(8,28,'◀   ▶   ↻',18)
 box(91,29,410,24,'#ffffff');text(96,32,'http://ru.wikipedia.org/wiki/'+('Прогулка' if state<3 else 'Каменная_вошь'),14)
 box(0,60,512,270,'#fcfbf2')
 box(0,60,83,270,'#e1e4eb');text(13,73,'W',54,'#151326',True)
 for j,label in enumerate(['Статья','История','Править','Помощь']):text(6,153+j*24,label,13,blue)
 line((83,60),(83,330),'#8f9dbc')
 text(99,74,'Прогулка' if state<3 else 'Каменная вошь',32,'#161421',True)
 line((99,117),(496,117),'#878895')
 if state<3:
  text(100,131,'Материал из Википедии',16)
  text(100,171,'Сегодня',23 if state>0 else 18,blue if state>0 else '#212121',True)
  text(100,210,'См. также',16)
  if state>=2:
   text(100,241,'Каменная вошь',26,blue,True,True)
   line((100,275),(346,275),blue,2)
  else:text(100,246,'Прогулка по Википедии',23,blue,True)
  text(100,303,'[ E ]    Перейти по ссылке',16,blue)
  for i in range(5):
   x=411+3*i;y=167-3*i
   d.rectangle((x,y,x+61,y+73),fill='white',outline='#687499')
  text(427,167,'W',39,blue,True)
  for i in range(3):line((430,216+i*4),(475,216+i*4),'#838daf')
 else:
  text(100,133,'Steinlaus',18,'#805030',True)
  text(100,176,'Питание',18,blue)
  text(100,204,'Медицина',18,blue)
  text(100,232,'Берлин',18,blue)
  text(100,274,'Открыть архив   →',21,'#704292',True,True)
  for i in range(8):
   y=162+12*i;r=17+15*math.sin(math.pi*i/7)
   for sig in (-1,1):
    d.line([(402+sig*15,y),(402+sig*(r+12),y-6),(402+sig*(r+18),y+9)],fill='#4c3844',width=3)
   d.ellipse((402-r,y-10,402+r,y+11),fill='#797279',outline='#251f34',width=2)
  d.ellipse((383,138,420,163),fill='#392837')
  for x in (390,409):d.ellipse((x,145,x+5,150),fill=cream)
 box(0,330,512,30,'#c6c5c3');text(7,337,['Готово','Поиск…','Найдена 1 статья','Ссылка открыта','Готово'][state],14)
 text(420,337,'100 %',13)
 save('page%d'%state)
for j,(a,b) in enumerate([('КАМЕННАЯ ВОШЬ','01    /    ЧИТАЛЬНЫЙ ЗАЛ'),('КАМЕННАЯ ВОШЬ','Steinlaus    •    [ E ]'),('МЕДИЦИНА','02   /   [ E ]'),('БЕРЛИН','03   /   [ E ]'),('СЛОВАРЬ','04   /   [ E ]'),('АТЛАС','05   /   [ E ]'),('ШО','06   /   [ E ]'),('ЛИЛЛИАН','07   /   [ E ]')]):
 img=Image.new('RGB',(512,148),'#100e30');d=ImageDraw.Draw(img)
 d.rectangle((4,4,507,143),outline='#be9156',width=4);d.rectangle((13,13,498,134),outline='#695134',width=2)
 text(256,54,a,35,cream,True,True,'mm');text(256,104,b,23,'#98cafa',False,True,'mm')
 save('sign%d'%j)
img=Image.new('RGB',(256,512),'#482532');d=ImageDraw.Draw(img)
for x in [6,21,222,238]:
 box(x,0,7,512,'#a17243')
for y in [16,246]:
 d.rectangle((35,y,213,y+215),fill='#251b2c',outline='#ab7e48',width=5)
 for x in [51,100,149]:box(x,y+12,39,191,'#46283b')
d.ellipse((184,229,234,279),fill='#cf9853',outline=cream,width=3)
save('gate')
img=Image.new('RGB',(512,148),'#100e30');d=ImageDraw.Draw(img)
for k,c in [(4,'#be9156'),(13,'#695134')]:d.rectangle((k,k,511-k,147-k),outline=c,width=3)
text(256,54,'ВИКИПЕДИЯ',37,cream,True,True,'mm');text(256,104,'ГЛАВНАЯ СТРАНИЦА',22,'#98cafa',False,True,'mm')
save('front')
img=Image.new('RGBA',(26,34));d=ImageDraw.Draw(img)
d.polygon([(1,1),(24,21),(15,21),(20,30),(14,33),(9,23),(1,30)],fill='white',outline='black',width=2)
save('arrow')
img=Image.new('RGB',(512,344),'#e7d5ab');d=ImageDraw.Draw(img)
for j in [5,14]:d.rectangle((j,j,511-j,343-j),outline='#563e39',width=3)
text(36,30,'Pschyrembel',45,'#4c262d',True,True)
text(37,97,'257. Auflage',23,'#4e3226',True)
line((36,141),(475,141),'#4e3226',3)
for j in range(7):
 for x in [36,273]:line((x,165+j*20),(x+179-12*(j%3),165+j*20),'#634639',4)
box(30,201,204,53,'#e7d5ab')
save('missing')
text(34,209,'Steinlaus',31,blue,True,True)
line((34,247),(197,247),blue,2)
box(34,94,200,40,'#e7d5ab')
text(37,97,'258. Auflage',23,'#4e3226',True)
save('restored')
