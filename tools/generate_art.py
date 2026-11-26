"""Original local illustration pipeline. Python stdlib + ImageMagick, no remote services.
Regenerates PNG sheets and keeps editable SVG sources. Coordinates in 192px cells.
"""
from pathlib import Path
import math, random, subprocess, wave, struct
ROOT=Path(__file__).resolve().parents[1]
MAGICK=Path('C:/Program Files/ImageMagick-7.1.2-Q16-HDRI/magick.exe')
random.seed(24)
DEFS='''<defs>
<linearGradient id="blue" x2=".7" y2="1"><stop stop-color="#73edff"/><stop offset=".5" stop-color="#26abec"/><stop offset="1" stop-color="#1778cc"/></linearGradient>
<linearGradient id="pink" x2=".4" y2="1"><stop stop-color="#ffd0f1"/><stop offset=".6" stop-color="#f18fc9"/><stop offset="1" stop-color="#d658ab"/></linearGradient>
<linearGradient id="green" x2=".3" y2="1"><stop stop-color="#d2ff66"/><stop offset=".5" stop-color="#81ec33"/><stop offset="1" stop-color="#35ba36"/></linearGradient>
<linearGradient id="gray" x2=".6" y2="1"><stop stop-color="#d5e1eb"/><stop offset=".55" stop-color="#8a9bb2"/><stop offset="1" stop-color="#5b687f"/></linearGradient>
<linearGradient id="gold" x2=".5" y2="1"><stop stop-color="#fff293"/><stop offset=".5" stop-color="#ffcf43"/><stop offset="1" stop-color="#f79528"/></linearGradient>
<linearGradient id="purple" x2=".7" y2="1"><stop stop-color="#dca0f4"/><stop offset="1" stop-color="#7443b0"/></linearGradient>
<linearGradient id="metal" x2=".3" y2="1"><stop stop-color="#a9cfdf"/><stop offset=".5" stop-color="#688da9"/><stop offset="1" stop-color="#3b526f"/></linearGradient>
<linearGradient id="dirt" x2="0" y2="1"><stop stop-color="#b57c4c"/><stop offset="1" stop-color="#624535"/></linearGradient>
<linearGradient id="stone" x2="1" y2="1"><stop stop-color="#b0a2c5"/><stop offset="1" stop-color="#66557e"/></linearGradient>
<linearGradient id="lava" x2="0" y2="1"><stop stop-color="#fff07c"/><stop offset=".3" stop-color="#ffb72c"/><stop offset="1" stop-color="#ed3f3d"/></linearGradient>
</defs>'''
def path(d,fill,stroke='#20334d',width=3.5,extra=''):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linejoin="round" stroke-linecap="round" {extra}/>'
def ell(x,y,rx,ry,fill,stroke='none',width=3):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>'
def rect(x,y,w,h,fill,r=6,stroke='#20334d',sw=3):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'
def star(x,y,r):
    points=[]
    for i in range(10):
        a=i*math.pi/5-math.pi/2; rr=r if i%2==0 else r*.47
        points.append(f'{x+math.cos(a)*rr:.1f},{y+math.sin(a)*rr:.1f}')
    return f'<polygon points="{" ".join(points)}" fill="url(#gold)" stroke="#b97529" stroke-width="3" stroke-linejoin="round"/>'
def save(name,w,h,body):
    src=ROOT/'assets/source'/f'{name.replace("/","_")}.svg'
    src.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{DEFS}{body}</svg>',encoding='utf8')
    out=ROOT/'assets'/f'{name}.png';out.parent.mkdir(parents=True,exist_ok=True)
    subprocess.run([str(MAGICK),'-background','none',str(src),str(out)],check=True,capture_output=True)
    print(name,flush=True)

def character(hero,pose,frame):
    t=frame/6*math.tau; stride=math.sin(t)*(11 if pose=='run' else 6 if pose=='walk' else 0)
    bob=math.sin(t)*2 if pose in ('idle','celebrate') else abs(math.sin(t))*3
    lean=7 if pose=='run' else -8 if pose=='damage' else 0
    lift=-8 if pose in ('jump','double_jump','celebrate') else 0
    c=['blue','pink','green','gray'][hero]
    s=ell(96,179,43,7,'#20334d',width=0).replace('fill="#20334d"','fill="#20334d" opacity=".15"')
    if pose=='die':
        return s+f'<g transform="translate(24,20) scale(.75) rotate({frame*8},96,110)" opacity="{1-frame*.12}">'+character(hero,'damage',0)+'</g>'
    s+=f'<g transform="translate(0,{bob+lift:.2f}) rotate({lean},96,145)">'
    if hero==2:
        s+=path('M62 82 Q42 58 56 48 Q73 43 73 70 M112 72 Q112 37 127 44 Q143 54 120 80','url(#green)')
        s+=path('M39 154 C33 119 55 92 76 86 C84 69 110 69 119 87 C143 97 162 123 158 151 Q154 177 98 177 Q48 178 39 154Z','url(#green)',width=4)
        s+=path('M54 116 Q62 99 78 98 M85 88 Q102 80 113 92','none','#eaffab',5)
        s+=ell(56,144,10,6,'#9cdf3d')+ell(136,144,10,6,'#9cdf3d')
        ey=120
    else:
        # Expressive tail, backpack and separate articulated limbs.
        s+=path('M67 143 C30 159 24 128 39 116 Q50 112 52 129 Q53 139 70 133',f'url(#{c})',width=4)
        if hero==3:
            s+=path('M35 120 L47 126 M34 134 L49 137','none','#354159',6)
        s+=rect(49,108,34,48,'#ad66cb' if hero==1 else '#526e88',10)
        s+=path('M54 117 L69 118 L69 143 L54 142Z','#eed7a1',width=2)
        s+=path('M74 139 Q60 151 61 162 L81 164 L94 143',f'url(#{c})')
        s+=f'<g transform="translate(0,{stride:.1f})">'+path('M91 141 Q99 159 115 160 L128 154 Q120 142 111 135',f'url(#{c})')+path('M107 157 Q126 147 134 159 Q137 170 108 171 L98 166Z','#304563')+'</g>'
        s+=f'<g transform="translate(0,{-stride:.1f})">'+path('M59 160 Q75 153 85 162 L90 169 Q74 178 54 171Z','#304563')+'</g>'
        s+=path('M72 108 Q92 98 116 111 L120 146 Q98 162 72 145Z',f'url(#{c})',width=4)
        s+=path('M86 115 Q102 106 111 118 L109 145 Q97 152 85 142Z','#f3fbff',width=2)
        s+=path('M68 112 Q52 120 53 136 Q59 144 66 134 L80 120',f'url(#{c})')
        arm='M115 115 Q127 126 138 115 Q146 104 150 114 Q158 126 139 136 Q126 137 116 127Z'
        if pose in ('jump','double_jump','celebrate'): arm='M115 115 Q128 99 129 83 Q133 71 143 78 Q153 85 142 99 L127 126Z'
        s+=path(arm,f'url(#{c})')
        # Ears are organic paths, distinct rabbit/cat/raccoon silhouettes.
        if hero==1:
            s+=path('M64 73 C34 31 39 7 54 8 Q75 14 82 65 M101 65 C102 19 124 3 136 17 Q146 33 118 77','url(#pink)',width=4)
            s+=path('M60 54 Q44 22 53 20 Q65 26 70 56 M112 54 Q116 26 130 24 Q133 33 119 57','#ffecf5','none')
        else:
            s+=path('M56 73 L51 27 Q56 17 82 54 M110 50 Q134 20 142 31 L135 84',f'url(#{c})',width=4)
            s+=path('M60 56 L59 34 L76 56 M119 58 L135 37 L131 69','#ffa8ba',width=2)
        s+=path('M49 83 Q46 55 80 50 Q115 42 139 68 L148 83 L139 89 L147 98 Q134 120 99 121 Q62 121 49 104 L56 98 L44 94Z',f'url(#{c})',width=4)
        s+=path('M58 88 Q67 74 80 87 Q92 92 103 87 Q118 76 137 92 Q136 112 103 114 Q72 116 58 103Z','#f5fbff',width=2)
        if hero==3:
            s+=path('M54 72 Q75 64 92 81 L88 94 Q64 98 55 86Z M101 81 Q117 65 135 73 L137 88 Q122 99 104 94Z','#374355',width=2)
        ey=83
        if hero==0:
            s+=path('M58 51 Q85 28 129 49 L130 59 Q96 47 64 62Z','#94643d')
            for x in [78,111]:
                s+=ell(x,50,17,11,'url(#gold)','#20334d')+ell(x,49,11,7,'#64d4eb','#80572f',2)+path(f'M{x-6} 46 l9 -2','none','#e6ffff',2)
        if hero==3:
            s+=path('M53 58 Q55 34 91 34 Q123 33 133 56 L147 62 L101 65Z','url(#gold)')
            s+=path('M62 52 Q79 37 99 41','none','#fff0ac',4)+rect(91,38,20,18,'#617e98',4)
        # Scarf, belt, explorer details.
        s+=path('M70 111 Q93 121 121 110 L116 124 Q91 133 69 121Z','#ffb33f' if hero==0 else '#f56b69' if hero==3 else '#9b5bc7',width=3)
        s+=path('M74 119 Q62 131 47 128 L54 116 L47 108 Q60 111 74 115Z','#ffb33f' if hero==0 else '#a766cc',width=3)
        s+=path('M74 145 Q97 153 116 144','none','#6c4839',6)+rect(90,145,12,10,'url(#gold)',2,sw=2)
        if hero==1: s+=star(56,65,15)
        if hero==3: s+=path('M118 137 L126 148 L122 153 L113 142 M126 148 L135 145 L138 149 L131 157 L125 155','#c9e4ef',width=2)
    # Eyes with brows, iris, glints and cheeks; blink only in one idle frame.
    for x in [78,115]:
        if (pose=='idle' and frame==5) or pose=='damage':
            s+=path(f'M{x-8} {ey} Q{x} {ey-7} {x+8} {ey}','none','#20334d',4)
        else:
            s+=ell(x,ey,10,14,'#fcffff','#20334d',2)+ell(x+2,ey+1,6.5,10,'#17354c')+ell(x+4,ey-5,3.5,4,'white')+ell(x-1,ey+5,1.5,2,'#a7e9ed')
        s+=path(f'M{x-7} {ey-19} Q{x} {ey-23} {x+6} {ey-18}','none','#28415a',3)
    s+=ell(63,ey+17,7,3,'#fb9ab1')+ell(133,ey+17,7,3,'#fb9ab1')
    s+=path(f'M91 {ey+15} Q97 {ey+10} 103 {ey+15} Q100 {ey+21} 96 {ey+19}Z','#24344b',width=2)
    if pose=='damage':s+=path(f'M88 {ey+31} Q98 {ey+20} 108 {ey+31}','none','#6f294b',3)
    else:
        s+=path(f'M86 {ey+25} Q98 {ey+35} 111 {ey+24} Q109 {ey+43} 98 {ey+43} Q89 {ey+39} 86 {ey+25}Z','#6f294b',width=2)
        s+=path(f'M94 {ey+37} Q101 {ey+31} 107 {ey+37}','#ff87aa','none')
    if pose=='double_jump': s+=path('M36 156 Q20 123 40 99 M151 160 Q175 145 164 112','none','#9defff',4)
    return s+'</g>'

ANIMS=['idle','walk','run','jump','double_jump','fall','damage','celebrate','die']
def make_heroes():
    for hero,name in enumerate(['niko','luma','bloop','trix']):
        body=''
        for row,pose in enumerate(ANIMS):
            for frame in range(6): body+=f'<g transform="translate({frame*192},{row*192})">{character(hero,pose,frame)}</g>'
        save(f'characters/{name}',1152,1728,body)

def scenery():
    # Painted distant scenery with atmosphere and silhouettes.
    for theme in range(3):
        body=''
        if theme==0:
            body+='<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#4cc5f4"/><stop offset="1" stop-color="#d2fbdf"/></linearGradient></defs>'
            body+=rect(0,0,1600,720,'url(#sky)',0,'none')+ell(1190,125,60,60,'#fff2b0')
            for x,y in [(120,110),(420,190),(810,90),(1300,230)]:
                body+=path(f'M{x-90} {y+25} Q{x-110} {y-6} {x-60} {y-13} Q{x-45} {y-65} {x} {y-38} Q{x+45} {y-65} {x+68} {y-20} Q{x+125} {y-15} {x+107} {y+25}Z','#eefeff','none')
            for i in range(9):
                x=i*210-50;y=300+(i%3)*50
                body+=path(f'M{x} 720 L{x+10} {y+70} L{x+65} {y} L{x+105} {y+30} L{x+145} {y-20} L{x+194} {y+45} L{x+220} 720Z','#80cdd5','none')
                body+=path(f'M{x+70} {y+120} L{x+68} 720 L{x+100} 720 L{x+101} {y+115}Z','#c3fbf5','none')
                body+=path(f'M{x+5} {y+65} Q{x+80} {y+15} {x+192} {y+45} L{x+190} {y+65} Q{x+70} {y+38} {x+5} {y+88}Z','#67c8ae','none')
            body+=path('M0 610 Q250 420 500 610 Q850 430 1130 600 Q1400 420 1600 570 L1600 720 L0 720Z','#58b8ab','none')
        elif theme==1:
            body+='<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#252856"/><stop offset="1" stop-color="#a36ab1"/></linearGradient></defs>'+rect(0,0,1600,720,'url(#sky)',0,'none')
            for x in range(0,1600,200):
                body+=rect(x+7,50,180,650,'#36375e',9,'#646087',5)
                for y in range(75,700,95):body+=rect(x+25,y,140,75,'#47426d',6,'#56527c',2)
                body+=rect(x+80,0,24,650,'url(#metal)',5)
            for x,y,r in [(180,270,120),(600,190,160),(1040,390,150),(1490,160,100)]:
                for i in range(12):body+=f'<g transform="translate({x},{y}) rotate({i*30})">'+rect(-18,-r,36,55,'#63618a',4,'#292a51',3)+'</g>'
                body+=ell(x,y,r*.8,r*.8,'#5e5a85','#292a51',7)+ell(x,y,r*.52,r*.52,'#353555','#77749d',8)
            body+=path('M0 580 L150 580 L150 440 L350 440 L350 530 L520 530 M1150 720 L1150 540 L1480 540 L1480 330 L1600 330','none','#c78659',28)
        else:
            body+='<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#28254e"/><stop offset="1" stop-color="#a75272"/></linearGradient></defs>'+rect(0,0,1600,720,'url(#sky)',0,'none')
            for x in range(-40,1700,220):
                body+=path(f'M{x} 720 L{x} 230 Q{x+100} 30 {x+200} 230 L{x+200} 720Z','#453455','#84617d',8)
                body+=path(f'M{x+35} 660 L{x+35} 255 Q{x+100} 105 {x+165} 255 L{x+165} 660Z','#372c4b','#a16c83',5)
                for y in range(270,700,76): body+=path(f'M{x} {y} L{x+30} {y} M{x+170} {y} L{x+200} {y}','none','#8b6684',3)
                body+=path(f'M{x+65} 250 L{x+65} 400 L{x+100} 375 L{x+135} 400 L{x+135} 250Z','#93445f','#d99b68',3)+star(x+100,300,18)
            body+=path('M0 710 Q200 655 400 700 T800 695 T1200 700 T1600 690 L1600 720 L0 720Z','url(#lava)','none')
        save(f'world/background_{theme}',1600,720,body)
        # Transparent foreground midground, trees/pipes/torches at varied scale.
        body=''
        for i in range(5):
            x=i*340+80
            if theme==0:
                body+=path(f'M{x-45} 720 Q{x+5} 525 {x-5} 350 Q{x-70} 285 {x-90} 210 L{x-62} 208 Q{x-20} 275 {x+20} 290 Q{x+40} 210 {x+30} 140 L{x+59} 141 Q{x+91} 280 {x+48} 435 Q{x+39} 565 {x+90} 720Z','#996c49','#426454',4)
                body+=path(f'M{x+5} 630 Q{x+35} 495 {x+20} 340 M{x+25} 292 L{x+42} 210 M{x-10} 329 L{x-58} 254','none','#ce9c65',9)
                for dx,dy,r in [(-85,200,86),(0,155,105),(85,220,90),(-45,290,75),(75,300,75)]:
                    body+=path(f'M{x+dx-r} {dy} Q{x+dx-r} {dy-r} {x+dx} {dy-r} Q{x+dx+r} {dy-r} {x+dx+r} {dy} Q{x+dx+r} {dy+r*.6} {x+dx} {dy+r*.6} Q{x+dx-r} {dy+r*.6} {x+dx-r} {dy}Z','#39936e','#277e66',3)
                    body+=path(f'M{x+dx-r*.65} {dy-r*.2} Q{x+dx-r*.4} {dy-r*.8} {x+dx+r*.25} {dy-r*.65}','none','#70c977',7)
            elif theme==1:
                body+=path(f'M{x} 0 L{x} 210 L{x+70} 210 L{x+70} 400','none','#343950',26)+path(f'M{x-5} 0 L{x-5} 205 L{x+65} 205 L{x+65} 400','none','#7b8fa6',13)
                for y in range(0,400,25):body+=ell(x+155,y,6,16,'none','#8997ad',4)
                body+=rect(x+127,390,60,55,'#ffc94c',5)+path(f'M{x+165} 398 l-20 22 h16 l-8 18 26 -28 h-17Z','#a36a29','none')
            else:
                body+=rect(x,0,38,720,'#67516e',4,'#99778d',4)
                for y in range(40,720,75):body+=path(f'M{x} {y} h38','none','#392e4c',5)
                body+=path(f'M{x+28} 400 L{x+65} 425 L{x+75} 373','none','#2b3048',10)
                body+=path(f'M{x+55} 386 C{x+25} 354 {x+67} 334 {x+67} 305 Q{x+112} 365 {x+80} 390Z','url(#lava)','#dc8d47',2)
        save(f'world/midground_{theme}',1600,720,body)

def tiles_props():
    for theme,material in enumerate(['dirt','metal','stone']):
        body=rect(0,0,192,192,f'url(#{material})',6,'#293951',4)
        for y in range(30,192,48):
            for x in range(-24 if y%96 else 0,192,64):body+=rect(x+4,y,59,43,['#a26d48','#6989a2','#8b789e'][theme],5,['#774f39','#39516d','#534363'][theme],3)
        if theme==0:
            body+=path('M0 1 L192 1 L192 22 Q183 39 176 23 L156 22 Q148 52 141 24 L121 24 Q117 38 109 23 L84 24 Q76 47 66 25 L43 24 Q31 43 26 23 L0 24Z','#71d747','#295c40',3)
            body+=path('M3 5 Q50 15 90 5 T190 6','none','#c8f27d',6)
        elif theme==1:
            body+=rect(0,0,192,25,'url(#gold)',3)
            for x in range(-20,192,44):body+=path(f'M{x} 22 l19 -20 h21 l-19 20Z','#283c52','none')
            for x in [12,180]:
                for y in [40,177]:body+=ell(x,y,5,5,'#d6e9ed','#30465c',2)
        else:body+=rect(0,0,192,22,'#cab9d7',5,'#544568',3)+path('M8 4 L180 4','none','#f0e1ed',3)
        save(f'world/tile_{theme}',192,192,body)
    body=''
    # atlas of 128px props: mushroom, flower, shrub, crate, button, gate, saw, spike, torch, portal, heart, star
    props=[]
    props.append(path('M52 119 L54 62 L76 62 L85 119Z','#fff0c4')+path('M10 71 Q14 8 64 11 Q112 10 121 69 Q66 88 10 71Z','#f36a78',width=4)+ell(43,36,13,10,'#fff3d9')+ell(88,49,14,11,'#fff3d9')+ell(21,61,7,7,'#fff3d9'))
    props.append(path('M64 123 Q52 90 64 58 M62 104 Q32 110 27 88 Q45 84 62 104 M63 84 Q81 61 101 72 Q90 96 63 94','none','#3a985c',8)+''.join(ell(64+math.cos(i*math.tau/5)*20,45+math.sin(i*math.tau/5)*20,14,15,'#ffd6eb','#be6f9b',2) for i in range(5))+ell(64,45,12,12,'#ffdb63'))
    props.append(path('M4 120 Q-4 87 25 82 Q13 48 46 52 Q61 15 83 53 Q118 41 112 79 Q140 92 122 120Z','#4fbc70','#267f5d',4)+path('M17 101 Q25 85 37 94 M53 67 Q63 51 74 69 M91 91 Q105 73 111 94','none','#9de583',5))
    props.append(rect(8,10,112,112,'#d88d49',6,'#674d37',4)+rect(18,20,92,92,'#f1ae56',2,'#9d673c',3)+path('M22 25 L107 108 M107 25 L22 108','none','#ac6d3f',13)+path('M26 25 L109 107 M106 25 L25 107','none','#ffcf78',5))
    props.append(rect(15,85,98,38,'url(#metal)',7)+path('M30 89 L34 63 Q66 48 96 63 L101 89Z','#f66c74')+ell(65,62,31,9,'#ffb2a2','#6b404d',3))
    props.append(rect(12,4,104,124,'url(#metal)',5)+rect(25,15,78,113,'#21374e',3)+''.join(rect(x,15,10,113,'url(#gold)',3) for x in [28,53,78]))
    saw=''
    for i in range(12):saw+=f'<g transform="translate(64,64) rotate({i*30})">'+path('M-12 -38 L-8 -62 L9 -53 L16 -33Z','#d3e6ef',width=2)+'</g>'
    props.append(saw+ell(64,64,43,43,'url(#metal)','#263b52',4)+ell(64,64,21,21,'#e6f3f6','#52677c',4)+ell(64,64,9,9,'#374d65'))
    props.append(path('M0 128 L21 69 L43 128 L64 61 L85 128 L107 68 L128 128Z','url(#metal)',width=3)+path('M21 80 L26 112 M64 73 L69 112 M107 80 L112 111','none','#f0fcff',3))
    props.append(path('M57 123 L51 67 L80 67 L74 123Z','#715360')+path('M48 76 Q22 44 54 16 L62 1 Q64 27 83 38 Q113 65 77 82Z','url(#lava)','#bc6b49',3)+path('M58 68 Q47 52 65 38 Q65 52 76 59 L73 73Z','#fff6af','none'))
    props.append(path('M16 127 L16 58 Q64 -22 112 58 L112 127 L95 127 L95 61 Q64 8 33 61 L33 127Z','url(#gold)',width=4)+path('M35 126 L35 62 Q64 10 93 62 L93 126Z','#5adbdc','#a8fff2',4)+star(64,69,21))
    props.append(path('M64 109 C-25 50 28 1 64 39 C105 -2 156 53 64 109Z','#ff6d83','#7a3b64',4)+path('M28 43 Q34 26 48 35','none','#ffcccf',6))
    props.append(star(64,65,51)+path('M42 37 L50 25','none','#fff9c5',5))
    for i,p in enumerate(props):body+=f'<g transform="translate({i*128},0)">{p}</g>'
    save('world/props',len(props)*128,128,body)
    # Three enemy sheets, each with four lively frames.
    for kind in range(3):
        body=''
        for f in range(4):
            p=''; bob=math.sin(f*math.pi/2)*3
            if kind==0:
                for i in range(11):p+=f'<g transform="translate(64,69) rotate({i*360/11})">'+path('M-10 -28 L0 -53 L12 -29Z','#c78ce4',width=3)+'</g>'
                p+=ell(64,68,35,35,'url(#purple)','#2d2e52',4)
            elif kind==1:
                p+=rect(26,91,25,23,'#354c68')+rect(81,91,25,23,'#354c68')+path('M64 30 L64 14','none','#77849d',5)+ell(64,12,7,7,'#ff6977','#26364e',2)+rect(15,31,98,67,'url(#metal)',12)+rect(26,44,76,34,'#20364e',7)
            else:
                p+=path('M10 39 L24 24 L109 24 L120 38 L120 119 L10 119Z','url(#purple)',width=5)+path('M26 28 L26 6 L47 19 L65 0 L83 19 L106 7 L103 27Z','url(#gold)',width=3)+path('M17 80 l17 -8 6 19 17 -12 M116 88 l-16 -9 -8 15','none','#bc6ac6',5)
            for x in [44,85]:p+=ell(x,62,10,13,'#fff4a0','#29314e',3)+ell(x+2,64,4,7,'#3e3159')
            p+=path('M38 47 L53 52 M76 52 L93 46','none','#26314d',5)+path('M51 88 Q65 77 80 88','none','#29314e',4)
            body+=f'<g transform="translate({f*128},{bob})">{p}</g>'
        save(f'enemies/enemy_{kind}',512,128,body)
    save('world/lava',256,128,path('M0 10 Q25 -6 50 10 T100 10 T150 10 T200 10 T256 10 L256 128 L0 128Z','url(#lava)','none')+path('M0 32 Q40 50 80 32 T160 32 T256 32 M-20 80 Q30 100 100 80 T256 80','none','#ffdf56',7))

def sounds():
    for name,freq,duration in [('jump',540,.12),('star',1050,.2),('hurt',180,.18),('switch',700,.14),('win',880,.5)]:
        samples=[]
        for i in range(int(22050*duration)):
            t=i/22050; env=(1-t/duration)**2; pitch=freq*(1+t*(2 if name in ('star','win') else -1))
            samples.append(struct.pack('<h',int(math.sin(t*pitch*math.tau)*env*6500)))
        with wave.open(str(ROOT/'assets/audio'/f'{name}.wav'),'wb') as w:w.setparams((1,2,22050,0,'NONE','not compressed'));w.writeframes(b''.join(samples))

def polish():
    logo='<g font-family="Arial" font-weight="900" text-anchor="middle" paint-order="stroke" stroke-linejoin="round">'
    logo+=path('M235 39 L228 8 L251 20 L272 1 L292 20 L318 7 L311 39Z','url(#gold)',width=5)
    logo+='<text x="275" y="105" font-size="84" fill="#f3ffff" stroke="#17386d" stroke-width="13">BLOCKY</text><text x="275" y="105" font-size="84" fill="#f3ffff" stroke="#5dbfec" stroke-width="3">BLOCKY</text>'
    logo+='<text x="275" y="184" font-size="87" fill="#ffbd39" stroke="#17386d" stroke-width="13">HEROES</text><text x="275" y="184" font-size="87" fill="url(#gold)" stroke="#ed7d34" stroke-width="3">HEROES</text></g>'
    logo+=star(38,49,18)+star(510,39,14)+star(526,140,17)
    save('ui/logo',550,200,logo)
    subprocess.run([str(MAGICK),str(ROOT/'assets/characters/niko.png'),'-crop','192x192+0+0','+repage','-resize','256x256',str(ROOT/'assets/ui/icon.png')],check=True,capture_output=True)
    # Original upbeat pentatonic theme, 16 bars, synthesized locally.
    rate=22050;beat=.30;notes=[72,76,79,81,79,76,74,67,72,74,76,79,76,74,72,67]
    duration=len(notes)*beat*4;samples=[]
    for i in range(int(rate*duration)):
        t=i/rate;step=int(t/beat);local=t%beat;note=notes[step%len(notes)]
        f=440*2**((note-69)/12);env=math.exp(-local*13)
        melody=(math.sin(math.tau*f*t)+.25*math.sin(math.tau*f*2*t))*env
        bass_note=[48,55,57,53][(step//4)%4];bf=440*2**((bass_note-69)/12)
        bass=math.sin(math.tau*bf*t)*math.exp(-local*8)*.35
        samples.append(struct.pack('<h',int((melody+bass)*2600)))
    with wave.open(str(ROOT/'assets/audio/music.wav'),'wb') as w:w.setparams((1,2,rate,0,'NONE','not compressed'));w.writeframes(b''.join(samples))

if __name__=='__main__':
    make_heroes();scenery();tiles_props();sounds();polish()
    (ROOT/'assets/ART_LICENSE.txt').write_text('Original illustrations and synthesized sound effects authored locally for Blocky Heroes 0.2.0 and 0.3.0. No downloaded stock, AI generation, external characters or paid services. Editable SVG sources in assets/source; regeneration: tools/generate_art.py and tools/generate_adventure_art.py. Project owner may use, modify and distribute these original assets with the game. Artistic approximation, not final reproduction of the supplied reference.\n',encoding='utf8')
