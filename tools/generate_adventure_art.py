"""Original 0.3.0 power/obstacle atlases; local stdlib + ImageMagick only."""
from pathlib import Path
import sys, math, wave, struct
sys.path.insert(0,str(Path(__file__).resolve().parent))
from generate_art import save,path,ell,rect,star,ROOT

def main():
    icons=[]
    colors=['#67dffc','#b6a5fc','#a3ec68','#ffc068','#ffa8e9','#b8faff']
    for i,c in enumerate(colors):
        s=ell(48,48,39,39,c,'#23435d',4)+ell(48,48,32,32,'none','#f2ffff',2)
        if i==0:s+=path('M53 16 L27 49 L45 49 L35 78 L72 40 L53 40 L65 16Z','#fff9d6',width=3)
        if i==1:s+=path('M48 19 Q65 31 76 28 L71 54 Q65 72 48 80 Q30 72 25 54 L20 28 Q35 31 48 19Z','#eaf5ff','#655294',3)+star(48,46,16)
        if i==2:s+=path('M31 72 L31 43 L20 43 L48 16 L76 43 L65 43 L65 72Z','#faffda','#3b7852',3)+path('M23 80 L73 80','none','#3b7852',4)
        if i==3:s+=path('M22 37 L37 20 L56 24 L62 39 L79 50 L64 76 L43 71 L30 53Z','#fff1c6','#96533b',3)+path('M35 31 L47 45 M46 26 L58 39 M38 63 L54 51','none','#d19b58',3)
        if i==4:s+=path('M14 41 Q48 -1 82 41 Q66 31 48 42 Q31 31 14 41Z','#fff0fe','#a45e9d',3)+path('M16 42 L48 78 L80 42 M48 43 L48 78','none','#a45e9d',3)
        if i==5:s+=path('M48 14 L72 45 L48 80 L24 45Z','#e2ffff','#508bad',3)+path('M48 14 L48 79 M24 45 L72 45','none','#8adfe9',2)
        icons.append(s)
    save('ui/powers',576,96,''.join(f'<g transform="translate({i*96},0)">{s}</g>' for i,s in enumerate(icons)))
    props=[]
    # 0..3 blocking walls, 4 bridge, 5 log, 6 boulder, 7 mushroom,
    # 8 conveyor, 9 press, 10 laser, 11 gear, 12 floating board, 13 rope.
    for c in ['#6bcbdf','#e8ab69','#bf92e2','#7b8da5']:
        p=rect(1,0,126,128,c,4,'#29445c',5)
        for x in [20,58,96]:p+=rect(x,5,21,118,c,3,'#416078',2)
        p+=path('M6 20 L122 108 M6 108 L122 20','none','#f1f6ce',8)+star(64,64,24)
        props.append(p)
    props.append(''.join(rect(i*25+2,34,24,42,'#bd935b',4,'#59493c',3) for i in range(5))+path('M0 30 L128 30 M0 82 L128 82','none','#765637',6))
    props.append(rect(3,33,120,65,'#9a694a',25,'#3b3e42',4)+ell(22,65,21,31,'#e7b876','#5e493c',4)+ell(22,65,11,18,'none','#ad794d',3)+path('M52 48 L108 48 M50 80 L112 80','none','#d49d64',5))
    props.append(path('M9 43 L33 13 L76 5 L114 33 L125 74 L102 111 L57 123 L19 103 L2 75Z','#8c949e','#354b61',5)+path('M24 45 L54 20 L80 36 L103 37 M18 83 L44 88 L50 112 M74 58 L61 78 L88 98','none','#bec6ce',6))
    props.append(path('M50 122 L49 71 L79 71 L85 122Z','#ffffd7',width=4)+path('M4 77 Q9 7 64 8 Q118 6 125 75 Q67 95 4 77Z','#f08eb7',width=4)+ell(34,47,15,12,'#fff6db')+ell(89,36,16,12,'#fff6db')+path('M46 15 Q63 5 80 14','none','#ffcee7',5))
    props.append(rect(0,43,128,46,'url(#metal)',10)+path('M20 52 L40 65 L20 78 M58 52 L78 65 L58 78 M95 52 L115 65 L95 78','none','#ffdc76',6))
    props.append(rect(50,0,28,85,'url(#metal)',4)+rect(8,64,112,51,'url(#metal)',5)+path('M13 75 L115 75','none','#ffc96b',8)+path('M20 77 l12 26 M49 77 l12 26 M78 77 l12 26','none','#32415a',9))
    props.append(rect(35,10,58,108,'url(#metal)',10)+ell(64,64,22,22,'#ff819f','#654e6b',4)+ell(64,64,12,12,'#fff3b4'))
    p=''
    for i in range(12):p+=f'<g transform="translate(64,64) rotate({i*30})">'+rect(-12,-61,24,32,'#d5a578',4)+'</g>'
    props.append(p+ell(64,64,46,46,'url(#metal)','#243c55',4)+ell(64,64,23,23,'#263d57','#d4e4e5',4))
    props.append(rect(0,40,128,40,'#8cbdbe',12)+path('M8 47 L116 47 M17 69 L106 69','none','#e5ffff',5))
    props.append(path('M64 0 Q45 30 64 56 T64 128','none','#966f4d',9)+path('M60 0 Q41 30 60 56 T60 128','none','#c5b47b',3))
    save('world/adventure',len(props)*128,128,''.join(f'<g transform="translate({i*128},0)">{p}</g>' for i,p in enumerate(props)))
    for name,f,d in [('power',740,.28),('impact',110,.26),('alarm',660,.5)]:
        samples=[]
        for i in range(int(22050*d)):
            t=i/22050;pitch=f*(1+t*1.4) if name!='alarm' else f*(1+.2*math.sin(t*30))
            samples.append(struct.pack('<h',int(math.sin(t*pitch*math.tau)*(1-t/d)*7000)))
        with wave.open(str(ROOT/'assets/audio'/f'{name}.wav'),'wb') as w:
            w.setparams((1,2,22050,0,'NONE','not compressed'));w.writeframes(b''.join(samples))

if __name__=='__main__':main()
